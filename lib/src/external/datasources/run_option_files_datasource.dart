import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/run_option_files_entity.dart';

/// The files in a project a run option can point at, and an env file's text.
class RunOptionFilesDatasource {
  const RunOptionFilesDatasource();

  Future<RunOptionFilesEntity> filesOf(String projectPath) async {
    final envFiles = (await _namesIn(projectPath)).where(_isEnvFile).toList();

    return RunOptionFilesEntity(
      dartFiles: [
        for (final folder in const ['lib', 'bin', 'tool'])
          ...await _dartMainsIn(projectPath, folder),
      ],
      pythonFiles: await _pythonFilesIn(projectPath),
      envFiles: envFiles..sort(),
    );
  }

  Future<bool> exists(String path) => File(path).exists();

  Future<bool> folderExists(String path) => Directory(path).exists();

  /// Empty when there is no such file.
  Future<String> envTextOf(String projectPath, String envFile) async {
    final file = File(p.join(projectPath, envFile));

    return await file.exists() ? file.readAsString() : '';
  }

  /// The closest folder from [file]'s up to [projectPath] holding one of
  /// [markerNames], or [projectPath] itself.
  Future<String> folderHoldingOf(
    String projectPath,
    String file,
    List<String> markerNames,
  ) async {
    var folder = p.dirname(p.normalize(p.join(projectPath, file)));

    while (p.isWithin(projectPath, folder)) {
      for (final markerName in markerNames) {
        if (await File(p.join(folder, markerName)).exists()) {
          return folder;
        }
      }

      folder = p.dirname(folder);
    }

    return projectPath;
  }

  Future<List<String>> _dartMainsIn(String projectPath, String folder) async {
    final mains = <String>[];

    for (final name in await _namesIn(p.join(projectPath, folder))) {
      final file = File(p.join(projectPath, folder, name));
      final isDart = name.endsWith('.dart');

      if (isDart &&
          RegExp(r'\bmain\s*\(').hasMatch(await file.readAsString())) {
        mains.add('$folder/$name');
      }
    }

    return mains..sort();
  }

  Future<List<String>> _pythonFilesIn(String projectPath) async {
    final files = <String>[];

    for (final name in await _namesIn(projectPath)) {
      if (name.endsWith('.py')) {
        files.add(name);
      }

      final folder = Directory(p.join(projectPath, name));
      final isFolder = name.startsWith('.') == false && await folder.exists();

      if (isFolder) {
        for (final inner in await _namesIn(folder.path)) {
          if (inner.endsWith('.py')) {
            files.add('$name/$inner');
          }
        }
      }
    }

    return files..sort();
  }

  bool _isEnvFile(String name) => name.endsWith('.env');

  Future<List<String>> _namesIn(String folderPath) async {
    final folder = Directory(folderPath);

    if (await folder.exists() == false) {
      return const [];
    }

    return [await for (final entity in folder.list()) p.basename(entity.path)];
  }
}
