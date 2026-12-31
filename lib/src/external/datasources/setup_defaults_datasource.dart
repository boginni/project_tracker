import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/setup_step_entity.dart';
import 'flutter_datasource.dart';

class SetupDefaultsDatasource {
  const SetupDefaultsDatasource(this.flutterDatasource);

  final FlutterDatasource flutterDatasource;

  static final _workspaceMember = RegExp(
    r'^resolution:\s*workspace',
    multiLine: true,
  );
  static final _buildRunner = RegExp(r'^\s+build_runner:', multiLine: true);

  /// Returns what a Dart or Flutter project needs after it is cloned.
  ///
  /// Dependencies come first, then strings, then `build_runner`, in the
  /// project and in each of its `packages/`. Empty for other projects.
  Future<List<SetupStepEntity>> stepsOf(String projectPath) async {
    if (await flutterDatasource.isDartProject(projectPath) == false) {
      return const [];
    }

    final dependencySteps = <SetupStepEntity>[];
    final stringSteps = <SetupStepEntity>[];
    final buildSteps = <SetupStepEntity>[];
    final packageFolders = await _packageFoldersOf(projectPath);
    var hasFlutter = await flutterDatasource.isFlutterProject(projectPath);

    for (final folder in packageFolders) {
      hasFlutter =
          hasFlutter ||
          await flutterDatasource.isFlutterProject(p.join(projectPath, folder));
    }

    for (final folder in ['', ...packageFolders]) {
      final packagePath = p.join(projectPath, folder);
      final pubspec = await File(
        p.join(packagePath, 'pubspec.yaml'),
      ).readAsString();
      final isResolvedByRoot =
          folder.isNotEmpty && _workspaceMember.hasMatch(pubspec);

      if (isResolvedByRoot == false) {
        dependencySteps.add(
          SetupStepEntity(
            command: hasFlutter ? 'flutter pub get' : 'dart pub get',
            workingDirectory: folder,
          ),
        );
      }

      if (await File(p.join(packagePath, 'l10n.yaml')).exists()) {
        stringSteps.add(
          SetupStepEntity(
            command: 'flutter gen-l10n',
            workingDirectory: folder,
          ),
        );
      }

      if (_buildRunner.hasMatch(pubspec)) {
        buildSteps.add(
          SetupStepEntity(
            command: 'dart run build_runner build --delete-conflicting-outputs',
            workingDirectory: folder,
          ),
        );
      }
    }

    return [...dependencySteps, ...stringSteps, ...buildSteps];
  }

  Future<List<String>> _packageFoldersOf(String projectPath) async {
    final packages = Directory(p.join(projectPath, 'packages'));

    if (await packages.exists() == false) {
      return const [];
    }

    final folders = <String>[];

    await for (final entry in packages.list()) {
      if (await flutterDatasource.isDartProject(entry.path)) {
        folders.add(p.join('packages', p.basename(entry.path)));
      }
    }

    return folders..sort();
  }
}
