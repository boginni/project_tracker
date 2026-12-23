import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/project_install_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_install_repository_impl.dart';

void main() {
  late Directory sandbox;
  late String project;
  late String defaultScript;
  late ProjectInstallRepositoryImpl repository;

  Future<void> write(String relativePath) async {
    final file = File(p.join(project, relativePath));

    await file.parent.create(recursive: true);
    await file.writeAsString('');
  }

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('project_install_test');
    project = p.join(sandbox.path, "it's_app");
    defaultScript = p.join(sandbox.path, 'tool', 'install_linux_app.sh');
    await Directory(project).create();
    await File(defaultScript).create(recursive: true);
    repository = ProjectInstallRepositoryImpl(
      ProjectInstallDatasource(p.dirname(defaultScript)),
    );
  });

  tearDown(() async {
    await sandbox.delete(recursive: true);
  });

  test(
    'given a project with its own install script when installing then that script runs in the project',
    () async {
      await write('scripts/install_linux.sh');
      await write('linux/CMakeLists.txt');
      await write('pubspec.yaml');

      final params = (await repository.getInstallCommand(project)).success;

      expect(params.workingDirectory, project);
      expect(params.initialCommand, "bash 'scripts/install_linux.sh'");
    },
  );

  test(
    'given a Flutter Linux app without its own script when installing then the default script runs on it',
    () async {
      await write('linux/CMakeLists.txt');
      await write('pubspec.yaml');

      final params = (await repository.getInstallCommand(project)).success;

      expect(
        params.initialCommand,
        "bash '$defaultScript' '${project.replaceAll("'", r"'\''")}'",
      );
    },
  );

  test(
    'given a project that is neither when installing then it fails with no install script',
    () async {
      await write('pubspec.yaml');

      final result = await repository.getInstallCommand(project);

      expect(result.failure, isA<InstallScriptNotFoundFailure>());
    },
  );
}
