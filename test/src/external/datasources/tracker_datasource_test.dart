import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/rule_report_status_enum.dart';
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
      expect(await datasource.getRules(), isEmpty);
      expect(await datasource.getReports('0001-x'), isEmpty);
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

  test('given rules and reports when reading then they are parsed', () async {
    write(
      'rules/0002-b/rule.json',
      '{"id": "0002-b", "title": "B", "statement": "s", "interpretation": "i"}',
    );
    write(
      'rules/0001-a/rule.json',
      '{"title": "A", "statement": "enums end with _enum"}',
    );
    write(
      'rules/0001-a/reports/music_lib.json',
      '''
{
  "project": "music_lib",
  "status": "already_covered",
  "summary": "ok",
  "changes": [{"file": "CLAUDE.md", "description": "added line"}],
  "refactor": {"needed": true, "summary": "3 enums", "affectedFiles": 3, "examples": ["lib/a.dart"], "suggestion": "rename"}
}
''',
    );
    write(
      'rules/0001-a/reports/violin_app.json',
      '{"status": "weird", "refactor": {"needed": false}}',
    );

    final rules = await datasource.getRules();
    final reports = await datasource.getReports('0001-a');

    expect(rules.map((rule) => rule.id), ['0001-a', '0002-b']);
    expect(rules.first.title, 'A');
    expect(reports.first.status, RuleReportStatusEnum.alreadyCovered);
    expect(reports.first.changes.single.file, 'CLAUDE.md');
    expect(reports.first.refactor?.affectedFiles, 3);
    expect(reports.last.projectName, 'violin_app');
    expect(reports.last.status, RuleReportStatusEnum.failed);
    expect(reports.last.refactor, isNull);
  });

  test(
    'given a file change when fingerprinting then the result differs',
    () async {
      write('projects.json', '{"projects": []}');
      final before = await datasource.fingerprint();

      write('rules/0001-a/rule.json', '{}');
      final after = await datasource.fingerprint();

      expect(after, isNot(before));
    },
  );
}
