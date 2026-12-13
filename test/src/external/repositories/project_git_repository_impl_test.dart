import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/git_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_changes_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_git_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

void main() {
  late Directory root;
  late Directory app;
  late Directory lib;
  late ProjectGitRepositoryImpl repository;

  Future<void> git(Directory directory, List<String> args) async {
    final result = await Process.run(
      'git',
      args,
      workingDirectory: directory.path,
    );
    expect(result.exitCode, 0, reason: '${result.stderr}');
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('git_repo_test');
    app = Directory('${root.path}/app')..createSync();
    lib = Directory('${root.path}/lib')..createSync();

    for (final directory in [app, lib]) {
      await git(directory, ['init', '-q', '-b', 'main']);
      await git(directory, ['config', 'user.email', 'test@example.com']);
      await git(directory, ['config', 'user.name', 'Test']);
      File('${directory.path}/a.txt').writeAsStringSync('one\n');
      await git(directory, ['add', '.']);
      await git(directory, ['commit', '-q', '-m', 'init']);
    }

    final tracker = _MockTrackerDatasource();
    when(tracker.getProjects).thenAnswer(
      (_) async => [
        TrackedProjectEntity(name: 'app', path: app.path),
        TrackedProjectEntity(name: 'lib', path: lib.path),
      ],
    );
    repository = ProjectGitRepositoryImpl(
      const GitDatasource(),
      ProjectChangesDatasource(
        tracker,
        const GitDatasource(),
        const _InlineIsolateDatasource(),
      ),
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  test(
    'given an edit and a new file when loading changes then the diff and the untracked file show',
    () async {
      File('${app.path}/a.txt').writeAsStringSync('two\n');
      File('${app.path}/b.txt').writeAsStringSync('new\n');

      final changes = (await repository.getChanges(['app'])).success.single;

      expect(changes.diffs.single.path, 'a.txt');
      expect(changes.diffs.single.addedLines, 1);
      expect(changes.untrackedPaths, ['b.txt']);
    },
  );

  test(
    'given messages for one project and none for the other when committing then only the first is committed',
    () async {
      File('${app.path}/a.txt').writeAsStringSync('two\n');
      File('${lib.path}/a.txt').writeAsStringSync('two\n');

      final results = (await repository.commitAll({
        'app': 'Change a',
        'lib': '  ',
      })).success;

      expect(results.map((r) => (r.projectName, r.isSuccess)), [
        ('app', true),
      ]);
      final log = await Process.run(
        'git',
        ['log', '-1', '--format=%s'],
        workingDirectory: app.path,
      );
      expect('${log.stdout}'.trim(), 'Change a');
      final libChanges = (await repository.getChanges(['lib'])).success.single;
      expect(libChanges.hasChanges, isTrue);
    },
  );

  test(
    'given nothing to commit when committing then the project reports a failure',
    () async {
      final results = (await repository.commitAll({'app': 'Nothing'})).success;

      expect(results.single.isSuccess, isFalse);
    },
  );
}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
