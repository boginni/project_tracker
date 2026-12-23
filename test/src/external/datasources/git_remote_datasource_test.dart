import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/external/datasources/git_remote_datasource.dart';

Future<void> _git(String directory, List<String> arguments) async {
  final result = await Process.run(
    'git',
    arguments,
    workingDirectory: directory,
  );

  if (result.exitCode != 0) {
    throw StateError('${result.stderr}');
  }
}

void main() {
  late Directory sandbox;
  const datasource = GitRemoteDatasource();

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('git_remote_test');
  });

  tearDown(() async {
    await sandbox.delete(recursive: true);
  });

  test(
    'given a folder that is not a repository when reading its remote then it is null',
    () async {
      expect(await datasource.remoteUrl(sandbox.path), isNull);
      expect(
        await datasource.remoteUrl(p.join(sandbox.path, 'missing')),
        isNull,
      );
    },
  );

  test(
    'given a repository without remote when reading its remote then it is null',
    () async {
      await _git(sandbox.path, ['init', '-q']);

      expect(await datasource.remoteUrl(sandbox.path), isNull);
    },
  );

  test(
    'given a repository with a remote when cloning it then the clone has the same remote',
    () async {
      final origin = p.join(sandbox.path, 'origin.git');
      final work = p.join(sandbox.path, 'work');
      final clone = p.join(sandbox.path, 'clone');

      await _git(sandbox.path, ['init', '-q', '--bare', origin]);
      await _git(sandbox.path, ['clone', '-q', origin, work]);

      expect(await datasource.remoteUrl(work), origin);

      await datasource.clone(origin, clone);

      expect(await datasource.remoteUrl(clone), origin);
    },
  );

  test(
    'given a destination that already has files when cloning then it throws',
    () async {
      final origin = p.join(sandbox.path, 'origin.git');
      final taken = Directory(p.join(sandbox.path, 'taken'));

      await _git(sandbox.path, ['init', '-q', '--bare', origin]);
      await taken.create();
      await File(p.join(taken.path, 'file')).writeAsString('x');

      expect(
        () => datasource.clone(origin, taken.path),
        throwsA(isA<ProcessException>()),
      );
    },
  );
}
