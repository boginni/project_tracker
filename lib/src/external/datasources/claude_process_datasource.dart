import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:error_handler_with_result/error_handler_with_result.dart';

class ClaudeProcessDatasource {
  ClaudeProcessDatasource(
    this._process, {
    required this.messages,
    required this.errorOutput,
  });

  final Process _process;
  final Stream<Map<String, dynamic>> messages;
  final Future<String> errorOutput;

  int get pid => _process.pid;

  Future<int> get exitCode => _process.exitCode;

  /// Fails once Claude has closed its input: there is no one to write to.
  Result<void> write(Map<String, Object?> message) {
    try {
      _process.stdin.writeln(jsonEncode(message));

      return const Result.success();
    } on StateError catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  void kill() => _process.kill();
}
