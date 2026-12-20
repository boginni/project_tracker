import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/failures/tracker_failures.dart';
import '../formats/json_object_format.dart';
import '../settings/claude_settings.dart';
import 'claude_process_datasource.dart';

class ClaudeChatDatasource {
  final String trackerDirectory;
  final String configuredClaudeDirectory;

  const ClaudeChatDatasource(
    this.trackerDirectory,
    this.configuredClaudeDirectory,
  );

  String get claudeDirectory => configuredClaudeDirectory.isNotEmpty
      ? configuredClaudeDirectory
      : p.join(Platform.environment['HOME'] ?? '', '.claude');

  Future<List<String>> transcriptLines(String sessionId) async {
    final projects = Directory(p.join(claudeDirectory, 'projects'));

    if (await projects.exists() == false) {
      return const [];
    }

    for (final folder
        in (await projects.list().toList()).whereType<Directory>()) {
      final file = File(p.join(folder.path, '$sessionId.jsonl'));

      if (await file.exists()) {
        return file.readAsLines();
      }
    }

    return const [];
  }

  Future<ClaudeProcessDatasource> start({
    String? workingDirectory,
    String? resumeSessionId,
    bool isAutoMode = false,
  }) async {
    final directory =
        workingDirectory ?? p.dirname(p.absolute(trackerDirectory));

    if (await Directory(directory).exists() == false) {
      throw ProjectFolderNotFoundFailure(directory, StackTrace.current);
    }

    final process = await Process.start(
      'claude',
      [
        '-p',
        '--input-format',
        'stream-json',
        '--output-format',
        'stream-json',
        '--verbose',
        '--include-partial-messages',
        '--permission-prompt-tool',
        'stdio',
        '--model',
        claudeModel,
        '--disallowedTools',
        'AskUserQuestion',
        if (isAutoMode) ...['--permission-mode', 'auto'],
        if (resumeSessionId != null) ...['--resume', resumeSessionId],
      ],
      workingDirectory: directory,
    );

    unawaited(process.stdin.done.then((_) {}, onError: (Object _) {}));

    return ClaudeProcessDatasource(
      process,
      messages: process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .expand((line) => [?const JsonObjectFormat().tryRead(line)]),
      errorOutput: process.stderr.transform(utf8.decoder).join(),
    );
  }
}
