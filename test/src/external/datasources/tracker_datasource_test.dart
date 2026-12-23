import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';

void main() {
  late Directory root;
  late TrackerDatasource datasource;

  setUp(() {
    root = Directory.systemTemp.createTempSync('tracker_test');
    datasource = TrackerDatasource(root.path);
  });

  tearDown(() => root.deleteSync(recursive: true));

  void write(String relativePath, String content) {
    File('${root.path}/$relativePath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  test(
    'given an empty tracker when reading then nothing is returned',
    () async {
      expect(await datasource.getProjects(), isEmpty);
    },
  );

  test('given saved projects when reading them then they round trip', () async {
    await datasource.saveProjects([
      TrackedProjectEntity(
        name: 'music_lib',
        path: '/tmp/music_lib',
        addedAt: DateTime.utc(2026, 12, 5),
      ),
    ]);

    final projects = await datasource.getProjects();

    expect(projects.single.name, 'music_lib');
    expect(projects.single.path, '/tmp/music_lib');
    expect(projects.single.addedAt, DateTime.utc(2026, 12, 5));
  });

  test(
    'given a file change when fingerprinting then the result differs',
    () async {
      write('projects.json', '{"projects": []}');
      final before = await datasource.fingerprint();

      write('principles/0001-a/principle.json', '{}');
      final after = await datasource.fingerprint();

      expect(after, isNot(before));
    },
  );

  test(
    'given agent runs when saving them then their ids are kept together',
    () async {
      expect(await datasource.getAgentSessionIds(), isEmpty);

      for (final id in ['s1', 's2']) {
        await datasource.addAgentSession(
          id: id,
          name: 'app · Sync',
          startedAt: DateTime.utc(2026, 12, 12),
        );
      }

      expect(await datasource.getAgentSessionIds(), {'s1', 's2'});
    },
  );
}
