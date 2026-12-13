import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/principle_status_enum.dart';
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
      expect(await datasource.getPrinciples(), isEmpty);
      expect(await datasource.getPrinciple('0001-x'), isNull);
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
    'given principles when reading then they are parsed leniently',
    () async {
      write(
        'principles/0002-b/principle.json',
        '{"id": "0002-b", "title": "B", "status": "inactive", '
            '"scope": {"kind": "group", "id": "music"}, '
            '"proposals": ["0001-x", 3]}',
      );
      write(
        'principles/0001-a/principle.json',
        '{"title": "A", "statement": "enums end with Enum", '
            '"explanation": "e", "implementation": "i", "status": "weird"}',
      );
      write('principles/0003-c/notes.md', 'no principle.json');

      final principles = await datasource.getPrinciples();

      expect(principles.map((principle) => principle.id), ['0001-a', '0002-b']);
      expect(principles.first.title, 'A');
      expect(principles.first.implementation, 'i');
      expect(principles.first.status, PrincipleStatusEnum.active);
      expect(principles.last.status, PrincipleStatusEnum.inactive);
    },
  );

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
