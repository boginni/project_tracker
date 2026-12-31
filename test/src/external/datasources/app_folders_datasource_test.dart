import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/external/datasources/app_folders_datasource.dart';

void main() {
  late Directory sandbox;
  late String repository;

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('app_folders_test');
    repository = p.join(sandbox.path, 'project_tracker');
    await File(
      p.join(repository, 'tracker', 'projects.json'),
    ).create(recursive: true);
  });

  tearDown(() async {
    await sandbox.delete(recursive: true);
  });

  AppFoldersDatasource datasourceStartingAt(List<String> startFolders) =>
      AppFoldersDatasource(
        startFolders: startFolders,
        fallbackTrackerDirectory: '/home/me/code/project_tracker/tracker',
      );

  test(
    'given an app built inside the repository when resolving then its tracker and the folder beside it are used',
    () async {
      final folders = await datasourceStartingAt([
        '/',
        p.join(repository, 'build', 'macos', 'app.app', 'Contents', 'MacOS'),
      ]).resolve();

      expect(folders.trackerDirectory, p.join(repository, 'tracker'));
      expect(folders.projectsDirectory, sandbox.path);
      expect(folders.chosenTrackerDirectory, isNull);
    },
  );

  test(
    'given an app outside the repository when resolving then the fallback is used',
    () async {
      final folders = await datasourceStartingAt(['/']).resolve();

      expect(folders.trackerDirectory, '/home/me/code/project_tracker/tracker');
      expect(folders.projectsDirectory, '/home/me/code');
    },
  );

  test(
    'given chosen folders when resolving then they win over the found ones',
    () async {
      final folders = await datasourceStartingAt([repository]).resolve(
        chosenTrackerDirectory: '/chosen/tracker',
        chosenProjectsDirectory: '/chosen/projects',
      );

      expect(folders.trackerDirectory, '/chosen/tracker');
      expect(folders.projectsDirectory, '/chosen/projects');
    },
  );

  test(
    'given a repository folder when looking inside then its tracker is found',
    () async {
      final datasource = datasourceStartingAt(const []);

      expect(
        await datasource.trackerInside(repository),
        p.join(repository, 'tracker'),
      );
      expect(await datasource.trackerInside(sandbox.path), isNull);
    },
  );
}
