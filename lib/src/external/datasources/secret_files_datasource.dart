import 'dart:io';

import '../../domain/failures/tracker_failures.dart';
import '../dto/models/records/secret_file_record.dart';

/// The `secrets/` folder of a project, as [SecretFileRecord]s.
///
/// Each [SecretFileRecord.path] is where the file belongs in the project:
/// `secrets/lib/firebase_options.dart` belongs at `lib/firebase_options.dart`.
class SecretFilesDatasource {
  const SecretFilesDatasource({this.folderName = 'secrets'});

  final String folderName;

  Future<List<String>> listPaths(String projectPath) async {
    final folder = Directory('$projectPath/$folderName');

    if (await folder.exists() == false) {
      return const [];
    }

    final paths = <String>[];

    await for (final entity in folder.list(recursive: true)) {
      if (entity is File) {
        paths.add(entity.path.substring(folder.path.length + 1));
      }
    }

    return paths..sort();
  }

  /// Throws [NoSecretsFolderFailure] when the folder is missing or empty.
  Future<List<SecretFileRecord>> read(String projectPath) async {
    final folder = Directory('$projectPath/$folderName');

    if (await folder.exists() == false) {
      throw const NoSecretsFolderFailure();
    }

    final files = <SecretFileRecord>[];

    await for (final entity in folder.list(recursive: true)) {
      if (entity is File) {
        files.add(
          SecretFileRecord(
            path: entity.path.substring(folder.path.length + 1),
            bytes: await entity.readAsBytes(),
          ),
        );
      }
    }

    if (files.isEmpty) {
      throw const NoSecretsFolderFailure();
    }

    return files;
  }

  /// Writes [file] under `secrets/` and at its original path in the project.
  Future<void> write(String projectPath, SecretFileRecord file) async {
    final segments = file.path.split('/');
    final isInsideProject =
        file.path.isNotEmpty &&
        file.path.startsWith('/') == false &&
        segments.contains('..') == false;

    if (isInsideProject == false) {
      throw ArgumentError.value(file.path, 'file.path', 'leaves the project');
    }

    for (final path in [
      '$projectPath/$folderName/${file.path}',
      '$projectPath/${file.path}',
    ]) {
      final target = File(path);

      await target.parent.create(recursive: true);
      await target.writeAsBytes(file.bytes, flush: true);
    }
  }
}
