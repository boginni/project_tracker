import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/git_remote_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/git_remote_datasource.dart';
import 'package:project_tracker/src/external/repositories/git_remote_repository_impl.dart';

void main() {
  late Directory repository;
  const remotes = GitRemoteRepositoryImpl(GitRemoteDatasource());

  setUp(() async {
    repository = await Directory.systemTemp.createTemp('git_remotes_test');
    await Process.run('git', ['init', '-q'], workingDirectory: repository.path);
  });

  tearDown(() async {
    await repository.delete(recursive: true);
  });

  Future<Map<String, String>> remotesByName() async {
    final listed = (await remotes.getRemotes(repository.path)).success;

    return {for (final remote in listed) remote.name: remote.url};
  }

  test(
    'given a repository when adding, editing and removing remotes then git has each change',
    () async {
      expect(await remotesByName(), isEmpty);

      await remotes.addRemote(
        repository.path,
        const GitRemoteEntity(name: 'origin', url: 'git@host:a.git'),
      );
      expect(await remotesByName(), {'origin': 'git@host:a.git'});

      await remotes.updateRemote(
        repository.path,
        'origin',
        const GitRemoteEntity(name: 'github', url: 'git@host:b.git'),
      );
      expect(await remotesByName(), {'github': 'git@host:b.git'});

      await remotes.removeRemote(repository.path, 'github');
      expect(await remotesByName(), isEmpty);
    },
  );

  test(
    'given a remote that already exists when adding it again then git refuses with its message',
    () async {
      const origin = GitRemoteEntity(name: 'origin', url: 'git@host:a.git');

      await remotes.addRemote(repository.path, origin);
      final result = await remotes.addRemote(repository.path, origin);

      expect(result.failure, isA<GitCommandFailure>());
      expect(
        (result.failure as GitCommandFailure).output,
        contains('already exists'),
      );
    },
  );
}
