import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';

void main() {
  late Directory root;
  const datasource = HarnessDatasource();

  setUp(() {
    root = Directory.systemTemp.createTempSync('harness_test');
  });

  tearDown(() => root.deleteSync(recursive: true));

  void write(String relativePath) {
    File('${root.path}/$relativePath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('content');
  }

  test(
    'given a project with harness files when scanning then all are listed',
    () async {
      write('CLAUDE.md');
      write('analysis_options.yaml');
      write('.claude/skills/review/SKILL.md');
      write('packages/app_l10n/CLAUDE.md');
      write('lib/main.dart');

      final harness = await datasource.getHarness(root.path);

      expect(harness.folderExists, isTrue);
      expect(harness.isGitRepository, isFalse);
      expect(harness.hasClaudeMd, isTrue);
      expect(
        harness.files.map((file) => file.relativePath).toSet(),
        {
          'CLAUDE.md',
          'analysis_options.yaml',
          '.claude/skills/review/SKILL.md',
          'packages/app_l10n/CLAUDE.md',
        },
      );
    },
  );

  test(
    'given a missing folder when scanning then it is reported missing',
    () async {
      final harness = await datasource.getHarness('${root.path}/nope');

      expect(harness.folderExists, isFalse);
      expect(harness.files, isEmpty);
    },
  );

  test(
    'given paths when resolving then only existing folders resolve',
    () async {
      expect(
        await datasource.resolveProjectFolder('  ${root.path}/ '),
        root.path,
      );
      expect(
        await datasource.resolveProjectFolder('${root.path}/nope'),
        isNull,
      );
      expect(
        datasource.projectName(root.path),
        root.uri.pathSegments[root.uri.pathSegments.length - 2],
      );
    },
  );
}
