import 'package:feature_git/feature_git.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/git_counts_entity.dart';

UnpushedCommitsEntity _git({
  String? remoteName,
  bool hasUpstream = false,
  int behind = 0,
  String branch = 'main',
}) => UnpushedCommitsEntity(
  repository: const GitRepositoryEntity(name: 'app', path: '/app'),
  remoteName: remoteName,
  workingTree: WorkingTreeEntity(
    branch: branch,
    hasUpstream: hasUpstream,
    behind: behind,
  ),
);

void main() {
  test(
    'given a repository without remote when counting then it is counted as without remote',
    () {
      final counts = GitCountsEntity.of(_git());

      expect(counts.withoutRemote, 1);
      expect(counts.unpublished, 0);
      expect(counts.branches, {'main'});
    },
  );

  test(
    'given a remote but no upstream when counting then the branch is unpublished',
    () {
      final counts = GitCountsEntity.of(_git(remoteName: 'origin'));

      expect(counts.withoutRemote, 0);
      expect(counts.unpublished, 1);
    },
  );

  test(
    'given commits on the remote when counting then the project is out of sync',
    () {
      final counts = GitCountsEntity.of(
        _git(remoteName: 'origin', hasUpstream: true, behind: 2),
      );

      expect(counts.isOutOfSync, isTrue);
      expect(counts.unpublished, 0);
    },
  );

  test(
    'given a group on two branches when summing then both branches are kept',
    () {
      final counts = [
        _git(remoteName: 'origin', hasUpstream: true),
        _git(branch: 'feature'),
      ].map(GitCountsEntity.of).fold(GitCountsEntity.zero, (a, b) => a + b);

      expect(counts.branches, {'main', 'feature'});
      expect(counts.withoutRemote, 1);
      expect(counts.isGitRepository, isTrue);
    },
  );

  test(
    'given no repositories when summing then it is not a git repository',
    () {
      expect(GitCountsEntity.zero.isGitRepository, isFalse);
    },
  );
}
