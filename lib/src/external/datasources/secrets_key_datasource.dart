import 'dart:convert';
import 'dart:io';

import 'package:feature_file_picker/feature_file_picker.dart';

import '../../domain/failures/tracker_failures.dart';

class SecretsKeyDatasource {
  const SecretsKeyDatasource(
    this.picker, {
    this.suggestedName = 'project_tracker_secrets.key',
    this.keyLength = 32,
  });

  final FilePicker picker;
  final String suggestedName;
  final int keyLength;

  /// Throws [SecretsKeyUnreadableFailure] when [path] holds no key.
  Future<List<int>> read(String path) async {
    final file = File(path);

    if (await file.exists() == false) {
      throw const SecretsKeyUnreadableFailure();
    }

    try {
      final keyBytes = base64Decode((await file.readAsString()).trim());

      if (keyBytes.length != keyLength) {
        throw const SecretsKeyUnreadableFailure();
      }

      return keyBytes;
    } on FormatException catch (error, stackTrace) {
      throw SecretsKeyUnreadableFailure(stackTrace, error);
    }
  }

  Future<String?> pick() async {
    final file = await picker.pickFile();

    return file?.path;
  }

  /// Asks where to save [keyBytes] and returns that path.
  Future<String?> save(List<int> keyBytes) async {
    final path = await picker.pickSaveLocation(suggestedName: suggestedName);

    if (path == null) {
      return null;
    }

    final file = File(path);

    await file.writeAsString(base64Encode(keyBytes), flush: true);
    await Process.run('chmod', ['600', path]);

    return path;
  }
}
