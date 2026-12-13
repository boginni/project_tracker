import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/enums/file_change_kind_enum.dart';
import 'package:project_tracker/src/external/datasources/git_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_comparison_datasource.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('base_test'));

  tearDown(() => root.deleteSync(recursive: true));

  String file(String name, String text) =>
      (File('${root.path}/$name')..writeAsStringSync(text)).path;

  test(
    'given base and project files when comparing then only differences are listed, by relative path',
    () async {
      final differences =
          await const HarnessComparisonDatasource(GitDatasource()).compare(
            fromByRelativePath: {
              'CLAUDE.md': file('base.md', 'rule a\nrule b\n'),
              'same.yaml': file('base.yaml', 'x\n'),
              '.claude/only_base.md': file('only_base.md', 'skill\n'),
            },
            toByRelativePath: {
              'CLAUDE.md': file('project.md', 'rule a\nrule c\n'),
              'same.yaml': file('project.yaml', 'x\n'),
              'AGENTS.md': file('agents.md', 'agents\n'),
            },
          );

      expect(differences.map((d) => (d.path, d.kind)), [
        ('.claude/only_base.md', FileChangeKindEnum.deleted),
        ('AGENTS.md', FileChangeKindEnum.added),
        ('CLAUDE.md', FileChangeKindEnum.modified),
      ]);
      expect(differences.last.addedLines, 1);
      expect(differences.last.removedLines, 1);
    },
  );
}
