import 'dart:convert';
import 'dart:io';

import '../../domain/failures/tracker_failures.dart';

class WakaTimeDatasource {
  const WakaTimeDatasource({this.customCliPath});

  final String? customCliPath;

  static const _plugin = 'project-tracker/0.1.0';

  static const _queuedOfflineExitCodes = {102, 112};

  static const _keyMissingExitCode = 104;

  String get cliPath =>
      customCliPath ??
      '${Platform.environment['HOME'] ?? ''}/.wakatime/wakatime-cli';

  Future<void> syncAgentActivity() async {
    await _run(['--sync-ai-activity', '--plugin', _plugin]);
  }

  /// Saves [apiKey] in `~/.wakatime.cfg`, where the editors read it too.
  Future<void> saveApiKey(String apiKey) async {
    await _run(['--config-write', 'api_key=$apiKey']);
  }

  Future<Map<String, dynamic>> readToday() async {
    final output = await _run([
      '--today',
      '--output',
      'raw-json',
      '--plugin',
      _plugin,
    ]);

    return jsonDecode(output) as Map<String, dynamic>;
  }

  Future<String> _run(List<String> arguments) async {
    if (!await File(cliPath).exists()) {
      throw WakaTimeNotInstalledFailure(cliPath, StackTrace.current);
    }

    final result = await Process.run(cliPath, arguments);
    final exitCode = result.exitCode;

    if (exitCode == _keyMissingExitCode) {
      throw WakaTimeKeyMissingFailure(StackTrace.current);
    }

    if (exitCode != 0 && !_queuedOfflineExitCodes.contains(exitCode)) {
      throw WakaTimeCommandFailure(
        exitCode,
        '${result.stderr}${result.stdout}'.trim(),
        StackTrace.current,
      );
    }

    return result.stdout as String;
  }
}
