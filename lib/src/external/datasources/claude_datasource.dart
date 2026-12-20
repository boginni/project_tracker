import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/claude_session_entity.dart';
import '../../domain/dto/entities/usage_record_entity.dart';
import '../dto/models/records/read_transcript_record.dart';
import '../dto/models/records/read_usage_record.dart';
import '../dto/models/records/transcript_file_record.dart';
import '../formats/claude_session_format.dart';
import '../dto/models/transcript_metadata_model.dart';
import '../formats/json_object_format.dart';
import '../formats/usage_record_format.dart';
import '../stores/claude_transcripts_store.dart';

const _metadataBatch = 16;

class ClaudeDatasource {
  const ClaudeDatasource(this.configuredDirectory, {required this.store});

  final String configuredDirectory;
  final ClaudeTranscriptsStore store;

  String get claudeDirectory => configuredDirectory.isNotEmpty
      ? configuredDirectory
      : p.join(Platform.environment['HOME'] ?? '', '.claude');

  Future<List<TranscriptMetadataModel>> projectTranscripts(
    String projectPath, {
    required int limit,
    required bool Function(TranscriptMetadataModel transcript) countsToLimit,
  }) async {
    final directory = Directory(p.join(claudeDirectory, 'projects'));

    if (await directory.exists() == false) {
      return [];
    }

    final encoded = projectPath.replaceAll(RegExp('[^A-Za-z0-9]'), '-');
    final files = <TranscriptFileRecord>[];

    for (final folder
        in (await directory.list().toList()).whereType<Directory>()) {
      final name = p.basename(folder.path);

      if (name != encoded && name.startsWith('$encoded-') == false) {
        continue;
      }

      for (final file in (await folder.list().toList()).whereType<File>()) {
        if (file.path.endsWith('.jsonl')) {
          final stat = await file.stat();

          files.add(
            TranscriptFileRecord(
              path: file.path,
              size: stat.size,
              modifiedAt: stat.modified,
            ),
          );
        }
      }
    }

    files.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    final transcripts = <TranscriptMetadataModel>[];

    for (
      var start = 0;
      start < files.length && transcripts.where(countsToLimit).length < limit;
      start += _metadataBatch
    ) {
      transcripts.addAll(
        (await _metadataOf(
          files.skip(start).take(_metadataBatch).toList(),
        )).where(
          (metadata) =>
              metadata.sessionId.isNotEmpty &&
              (metadata.cwd == projectPath ||
                  metadata.cwd.startsWith('$projectPath/')),
        ),
      );
    }

    return transcripts;
  }

  Future<List<TranscriptMetadataModel>> _metadataOf(
    List<TranscriptFileRecord> files,
  ) async {
    final pendingTranscripts = <ReadTranscriptRecord>[];

    for (final file in files) {
      final readTranscript = store.transcriptByPath[file.path];

      if (readTranscript == null || file.size < readTranscript.offset) {
        pendingTranscripts.add(ReadTranscriptRecord(path: file.path));
      } else if (file.size > readTranscript.offset) {
        pendingTranscripts.add(readTranscript);
      }
    }

    if (pendingTranscripts.isNotEmpty) {
      final readTranscripts = await Isolate.run(
        () => _readMetadata(pendingTranscripts),
      );

      for (final transcript in readTranscripts) {
        store.transcriptByPath[transcript.path] = transcript;
      }
    }

    return [
      for (final file in files) ?store.transcriptByPath[file.path]?.metadata,
    ];
  }

  Future<List<ClaudeSessionEntity>> liveSessions() async {
    final directory = Directory(p.join(claudeDirectory, 'sessions'));

    if (await directory.exists() == false) {
      return [];
    }

    final sessions = <ClaudeSessionEntity>[];

    for (final file in (await directory.list().toList()).whereType<File>()) {
      if (file.path.endsWith('.json') == false) {
        continue;
      }

      final pid = int.tryParse(p.basenameWithoutExtension(file.path));

      if (pid == null || await Directory('/proc/$pid').exists() == false) {
        continue;
      }

      final json = const JsonObjectFormat().tryRead(await file.readAsString());
      final session = json == null
          ? null
          : const ClaudeSessionFormat().fromJson(
              json,
              parentPid: await _parentPid(pid),
            );

      if (session != null) {
        sessions.add(session);
      }
    }

    return sessions;
  }

  Future<List<UsageRecordEntity>> usageRecords({
    required DateTime since,
  }) async {
    final directory = Directory(p.join(claudeDirectory, 'projects'));

    if (await directory.exists() == false) {
      return [];
    }

    final offsets = Map<String, int>.of(store.offsets);
    final results = await Isolate.run(
      () => _readChangedTranscripts(directory.path, offsets, since),
    );

    for (final transcript in results) {
      store.offsets[transcript.path] = transcript.offset;

      for (final record in transcript.usage) {
        store.usageByRequest[record.requestId] = record;
      }
    }

    store.usageByRequest.removeWhere(
      (_, record) => record.timestamp.isBefore(since),
    );

    return store.usageByRequest.values.toList();
  }

  Future<int?> _parentPid(int pid) async {
    final statResult = await _readProcessStat(pid);

    if (statResult.isFailure) {
      return null;
    }

    final stat = statResult.success;
    final fields = stat.substring(stat.lastIndexOf(')') + 2).split(' ');

    return int.tryParse(fields[1]);
  }

  Future<Result<String>> _readProcessStat(int pid) async {
    try {
      return Result.success(await File('/proc/$pid/stat').readAsString());
    } on FileSystemException catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<List<ReadUsageRecord>> _readChangedTranscripts(
    String directory,
    Map<String, int> offsets,
    DateTime since,
  ) async {
    final pendingTranscripts = <ReadUsageRecord>[];

    await for (final entity in Directory(directory).list(recursive: true)) {
      if (entity is! File || entity.path.endsWith('.jsonl') == false) {
        continue;
      }

      final stat = await entity.stat();

      if (stat.modified.isBefore(since)) {
        continue;
      }

      final offset = offsets[entity.path] ?? 0;

      if (stat.size != offset) {
        pendingTranscripts.add(
          ReadUsageRecord(
            path: entity.path,
            offset: stat.size < offset ? 0 : offset,
          ),
        );
      }
    }

    return [
      for (final transcript in pendingTranscripts)
        await _readUsageFrom(transcript),
    ];
  }

  static Future<ReadUsageRecord> _readUsageFrom(
    ReadUsageRecord transcript,
  ) async {
    final text = await _readWholeLines(transcript.path, transcript.offset);

    return text == null
        ? transcript
        : ReadUsageRecord(
            path: transcript.path,
            offset: transcript.offset + text.length,
            usage: [
              for (final line in _linesOf(text))
                ?const UsageRecordFormat().fromTranscriptLine(line),
            ],
          );
  }

  static Future<List<ReadTranscriptRecord>> _readMetadata(
    List<ReadTranscriptRecord> transcripts,
  ) async => [
    for (final transcript in transcripts) await _readMetadataFrom(transcript),
  ];

  static Future<ReadTranscriptRecord> _readMetadataFrom(
    ReadTranscriptRecord transcript,
  ) async {
    final text = await _readWholeLines(transcript.path, transcript.offset);

    return text == null
        ? transcript
        : ReadTranscriptRecord(
            path: transcript.path,
            offset: transcript.offset + text.length,
            metadata: transcript.metadata.withLines(_linesOf(text)),
          );
  }

  /// The bytes from [offset] to the last line's end, or null when there is no
  /// whole line yet: Claude may be writing it.
  static Future<Uint8List?> _readWholeLines(String path, int offset) async {
    final file = await File(path).open();

    try {
      final length = await file.length();

      await file.setPosition(offset);
      final bytes = await file.read(length - offset);
      final lastNewline = bytes.lastIndexOf(10);

      return lastNewline < 0 ? null : bytes.sublist(0, lastNewline + 1);
    } finally {
      await file.close();
    }
  }

  static List<String> _linesOf(Uint8List text) => const LineSplitter().convert(
    utf8.decode(text, allowMalformed: true),
  );
}
