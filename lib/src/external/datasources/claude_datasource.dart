import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/claude_session_entity.dart';
import '../../domain/dto/entities/usage_record_entity.dart';
import '../dto/models/claude_session_model.dart';
import '../dto/models/usage_record_model.dart';

class ClaudeDatasource {
  ClaudeDatasource(this.configuredDirectory);

  final String configuredDirectory;

  String get claudeDirectory => configuredDirectory.isNotEmpty
      ? configuredDirectory
      : p.join(Platform.environment['HOME'] ?? '', '.claude');

  final Map<String, int> _offsets = {};
  final Map<String, UsageRecordEntity> _recordsByRequest = {};

  Future<List<ClaudeSessionEntity>> liveSessions() async {
    final directory = Directory(p.join(claudeDirectory, 'sessions'));

    if (!directory.existsSync()) {
      return [];
    }

    final sessions = <ClaudeSessionEntity>[];

    for (final file in directory.listSync().whereType<File>()) {
      if (!file.path.endsWith('.json')) {
        continue;
      }

      final pid = int.tryParse(p.basenameWithoutExtension(file.path));

      if (pid == null || !Directory('/proc/$pid').existsSync()) {
        continue;
      }

      try {
        final json = jsonDecode(file.readAsStringSync());

        if (json is Map<String, dynamic>) {
          final session = ClaudeSessionModel.fromJson(
            json,
            parentPid: _parentPid(pid),
          );

          if (session != null) {
            sessions.add(session);
          }
        }
      } on FormatException {
        continue;
      }
    }

    return sessions;
  }

  Future<List<UsageRecordEntity>> usageRecords({
    required DateTime since,
  }) async {
    final directory = Directory(p.join(claudeDirectory, 'projects'));

    if (!directory.existsSync()) {
      return [];
    }

    final pending = <(String, int)>[];

    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.jsonl')) {
        continue;
      }

      final stat = entity.statSync();

      if (stat.modified.isBefore(since)) {
        continue;
      }

      final offset = _offsets[entity.path] ?? 0;

      if (stat.size != offset) {
        pending.add((entity.path, stat.size < offset ? 0 : offset));
      }
    }

    if (pending.isNotEmpty) {
      final results = await Isolate.run(() => _readFrom(pending));

      for (final (path, offset, records) in results) {
        _offsets[path] = offset;

        for (final record in records) {
          _recordsByRequest[record.requestId] = record;
        }
      }
    }

    _recordsByRequest.removeWhere(
      (_, record) => record.timestamp.isBefore(since),
    );

    return _recordsByRequest.values.toList();
  }

  int? _parentPid(int pid) {
    try {
      final stat = File('/proc/$pid/stat').readAsStringSync();
      final fields = stat.substring(stat.lastIndexOf(')') + 2).split(' ');

      return int.tryParse(fields[1]);
    } on FileSystemException {
      return null;
    }
  }

  static List<(String, int, List<UsageRecordEntity>)> _readFrom(
    List<(String, int)> files,
  ) {
    final results = <(String, int, List<UsageRecordEntity>)>[];

    for (final (path, offset) in files) {
      final file = File(path).openSync();

      try {
        final length = file.lengthSync();
        file.setPositionSync(offset);
        final bytes = file.readSync(length - offset);
        final lastNewline = bytes.lastIndexOf(10);

        if (lastNewline < 0) {
          results.add((path, offset, const []));
          continue;
        }

        final text = utf8.decode(
          bytes.sublist(0, lastNewline),
          allowMalformed: true,
        );

        results.add((
          path,
          offset + lastNewline + 1,
          [
            for (final line in const LineSplitter().convert(text))
              ?UsageRecordModel.fromTranscriptLine(line),
          ],
        ));
      } finally {
        file.closeSync();
      }
    }

    return results;
  }
}
