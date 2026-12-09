import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/failures/tracker_failures.dart';
import 'claude_cli_datasource.dart';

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

    if (!projects.existsSync()) {
      return const [];
    }

    for (final folder in projects.listSync().whereType<Directory>()) {
      final file = File(p.join(folder.path, '$sessionId.jsonl'));

      if (file.existsSync()) {
        return file.readAsLines();
      }
    }

    return const [];
  }

  Future<ClaudeChatProcess> start({
    String? workingDirectory,
    String? resumeSessionId,
    bool isAutoMode = false,
  }) async {
    final directory =
        workingDirectory ?? p.dirname(p.absolute(trackerDirectory));

    if (!Directory(directory).existsSync()) {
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
        ClaudeCliDatasource.model,
        '--disallowedTools',
        'AskUserQuestion',
        if (isAutoMode) ...['--permission-mode', 'auto'],
        if (resumeSessionId != null) ...['--resume', resumeSessionId],
      ],
      workingDirectory: directory,
    );

    unawaited(process.stdin.done.then((_) {}, onError: (Object _) {}));

    return ClaudeChatProcess(
      process,
      messages: process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .expand(_decode),
      errorOutput: process.stderr.transform(utf8.decoder).join(),
    );
  }

  static Iterable<Map<String, dynamic>> _decode(String line) {
    try {
      final json = jsonDecode(line);
      return json is Map<String, dynamic> ? [json] : const [];
    } on FormatException {
      return const [];
    }
  }
}

class ClaudeChatProcess {
  ClaudeChatProcess(
    this._process, {
    required this.messages,
    required this.errorOutput,
  });

  final Process _process;
  final Stream<Map<String, dynamic>> messages;
  final Future<String> errorOutput;

  Future<int> get exitCode => _process.exitCode;

  void write(Map<String, Object?> message) {
    try {
      _process.stdin.writeln(jsonEncode(message));
    } on StateError {
      return;
    }
  }

  void kill() => _process.kill();
}
