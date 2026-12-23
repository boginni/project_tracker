import 'dart:io';

import '../../domain/dto/entities/secret_file_entity.dart';
import '../../domain/dto/entities/secret_file_status_enum.dart';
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
    _checkInsideProject(file.path);

    for (final path in [
      '$projectPath/$folderName/${file.path}',
      '$projectPath/${file.path}',
    ]) {
      final target = File(path);

      await target.parent.create(recursive: true);
      await target.writeAsBytes(file.bytes, flush: true);
    }
  }

  Future<List<SecretFileEntity>> statusesOf(String projectPath) async {
    return [
      for (final path in await listPaths(projectPath))
        SecretFileEntity(
          path: path,
          status: await _statusOf(projectPath, path),
        ),
    ];
  }

  Future<SecretFileStatusEnum> _statusOf(
    String projectPath,
    String path,
  ) async {
    final installed = File('$projectPath/$path');

    if (await installed.exists() == false) {
      return SecretFileStatusEnum.notInstalled;
    }

    final savedBytes = await File(
      '$projectPath/$folderName/$path',
    ).readAsBytes();
    final installedBytes = await installed.readAsBytes();

    return _haveSameBytes(savedBytes, installedBytes)
        ? SecretFileStatusEnum.same
        : SecretFileStatusEnum.changed;
  }

  Future<int> install(String projectPath) async {
    final paths = await listPaths(projectPath);

    if (paths.isEmpty) {
      throw const NoSecretsFolderFailure();
    }

    for (final path in paths) {
      _checkInsideProject(path);

      final target = File('$projectPath/$path');

      await target.parent.create(recursive: true);
      await File('$projectPath/$folderName/$path').copy(target.path);
    }

    return paths.length;
  }

  Future<void> save(String projectPath, List<String> paths) async {
    for (final path in paths) {
      _checkInsideProject(path);

      final target = File('$projectPath/$folderName/$path');

      await target.parent.create(recursive: true);
      await File('$projectPath/$path').copy(target.path);
    }
  }

  bool _haveSameBytes(List<int> savedBytes, List<int> installedBytes) {
    if (savedBytes.length != installedBytes.length) {
      return false;
    }

    for (var index = 0; index < savedBytes.length; index++) {
      if (savedBytes[index] != installedBytes[index]) {
        return false;
      }
    }

    return true;
  }

  void _checkInsideProject(String path) {
    final isInsideProject =
        path.isNotEmpty &&
        path.startsWith('/') == false &&
        path.split('/').contains('..') == false;

    if (isInsideProject == false) {
      throw ArgumentError.value(path, 'path', 'leaves the project');
    }
  }
}
