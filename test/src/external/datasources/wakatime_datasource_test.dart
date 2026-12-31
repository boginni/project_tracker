import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/wakatime_datasource.dart';

void main() {
  late Directory sandbox;
  late File calls;
  late WakaTimeDatasource datasource;

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('wakatime_test');
    calls = File(p.join(sandbox.path, 'calls'));
    final cli = File(p.join(sandbox.path, 'wakatime-cli'));

    await cli.writeAsString('''
#!/bin/sh
echo "\$*" >> '${calls.path}'
case "\$*" in
  *--config-write*) exit 0 ;;
  *) exit 104 ;;
esac
''');
    await Process.run('chmod', ['+x', cli.path]);
    datasource = WakaTimeDatasource(customCliPath: cli.path);
  });

  tearDown(() async {
    await sandbox.delete(recursive: true);
  });

  test(
    'given no API key when reading today then it fails with key missing',
    () async {
      await expectLater(
        datasource.readToday(),
        throwsA(isA<WakaTimeKeyMissingFailure>()),
      );
    },
  );

  test(
    'given no API key when syncing the agents time then it fails with key missing and no key is made up',
    () async {
      await expectLater(
        datasource.syncAgentActivity(),
        throwsA(isA<WakaTimeKeyMissingFailure>()),
      );

      final lines = await calls.readAsLines();
      expect(lines, hasLength(1));
      expect(lines.single, isNot(contains('--key')));
    },
  );

  test(
    'given a key when saving then the CLI writes it',
    () async {
      await datasource.saveApiKey('waka_x');

      expect(
        await calls.readAsString(),
        contains('--config-write api_key=waka_x'),
      );
    },
  );
}
