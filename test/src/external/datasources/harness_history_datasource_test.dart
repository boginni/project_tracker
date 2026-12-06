import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';

void main() {
  late Directory sandbox;
  late HarnessHistoryDatasource history;
  late File setupClaudeMd;

  setUp(() async {
    sandbox = Directory.systemTemp.createTempSync('harness_history_test');
    history = HarnessHistoryDatasource(p.join(sandbox.path, 'history'));
    setupClaudeMd = File(p.join(sandbox.path, 'CLAUDE.md'))
      ..writeAsStringSync('rule one\n');
    await history.ensureRepository();
    await Process.run('git', [
      'config',
      'user.email',
      'test@example.com',
    ], workingDirectory: history.historyDirectory);
    await Process.run('git', [
      'config',
      'user.name',
      'test',
    ], workingDirectory: history.historyDirectory);
  });

  tearDown(() => sandbox.deleteSync(recursive: true));

  Future<void> mirror() => history.mirror({
    'setups/app/CLAUDE.md': setupClaudeMd.path,
    'projects/a/CLAUDE.md': setupClaudeMd.path,
  });

  test(
    'given harness edits when mirroring then they are pending until committed',
    () async {
      await mirror();
      final first = await history.commit('first');

      setupClaudeMd.writeAsStringSync('rule one\nrule two\n');
      await mirror();

      final pending = await history.pendingChanges();
      expect(pending.map((diff) => diff.path), [
        'projects/a/CLAUDE.md',
        'setups/app/CLAUDE.md',
      ]);

      final second = await history.commit('add rule two');
      final versions = await history.log();

      expect(versions.map((version) => version.message), [
        'add rule two',
        'first',
      ]);
      expect(versions.first.layers, {'setups/app', 'projects/a'});
      expect(await history.versionsSince(first!, ['setups/app']), 1);
      expect(await history.versionsSince(second!, ['setups/app']), 0);
      expect(await history.versionsSince('unknown', ['setups/app']), isNull);
      expect(await history.isAncestor(first, second), isTrue);
      expect(await history.isAncestor(second, first), isFalse);
      expect((await history.versionDiff(second)).first.addedLines, 1);
    },
  );

  test(
    'given nothing changed when committing then no version is made',
    () async {
      await mirror();
      await history.commit('first');
      await mirror();

      expect(await history.commit('again'), isNull);
      expect(await history.log(), hasLength(1));
    },
  );
}
