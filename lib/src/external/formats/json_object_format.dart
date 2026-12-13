import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';

/// The JSON files and lines the app shares with Claude: always an object, and
/// possibly half written, so what isn't one is read as nothing.
class JsonObjectFormat {
  const JsonObjectFormat();

  Map<String, dynamic>? tryRead(String text) {
    final readResult = read(text);

    return readResult.isFailure ? null : readResult.success;
  }

  Result<Map<String, dynamic>> read(String text) {
    try {
      return Result.success(jsonDecode(text) as Map<String, dynamic>);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  String write(Map<String, dynamic> json) =>
      '${const JsonEncoder.withIndent('  ').convert(json)}\n';
}
