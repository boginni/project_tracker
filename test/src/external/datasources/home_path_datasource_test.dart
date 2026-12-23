import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/environment_settings.dart';
import 'package:project_tracker/src/external/datasources/home_path_datasource.dart';

void main() {
  final home = Platform.environment['HOME'];

  test('given folders starting with ~/ when expanded then they start at the '
      'home folder and the others are kept', () {
    const datasource = HomePathDatasource();

    final environment = datasource.expandFoldersOf(
      const EnvironmentSettings(
        trackerDirectory: '~/StudioProjects/project_tracker/tracker',
        projectsDirectory: '/srv/projects',
        harnessHistoryDirectory: '',
        claudeDirectory: '~',
        firebaseProjectId: 'p',
      ),
    );

    expect(
      environment.trackerDirectory,
      '$home/StudioProjects/project_tracker/tracker',
    );
    expect(environment.projectsDirectory, '/srv/projects');
    expect(environment.harnessHistoryDirectory, '');
    expect(environment.claudeDirectory, home);
    expect(environment.firebaseProjectId, 'p');
    expect(datasource.expand('~user/x'), '~user/x');
  });

  test('given a path under the home folder when shortened then it starts '
      'with ~/ and expands back to itself', () {
    const datasource = HomePathDatasource();
    final path = '$home/StudioProjects/app';

    expect(datasource.shorten(path), '~/StudioProjects/app');
    expect(datasource.expand(datasource.shorten(path)), path);
    expect(datasource.shorten('/srv/app'), '/srv/app');
  });
}
