import 'package:feature_git/feature_git.dart';

/// Uncommitted files, commits to push and commits to pull, summed for a group.
class GitCountsEntity {
  const GitCountsEntity({
    this.uncommitted = 0,
    this.toPush = 0,
    this.toPull = 0,
    this.isGitRepository = true,
  });

  factory GitCountsEntity.of(UnpushedCommitsEntity git) {
    final workingTree = git.workingTree;

    return GitCountsEntity(
      uncommitted: workingTree?.files.length ?? 0,
      toPush: git.commitCount,
      toPull: workingTree?.behind ?? 0,
      isGitRepository: workingTree != null,
    );
  }

  static const zero = GitCountsEntity();

  final int uncommitted;
  final int toPush;
  final int toPull;
  final bool isGitRepository;

  GitCountsEntity operator +(GitCountsEntity otherCounts) => GitCountsEntity(
    uncommitted: uncommitted + otherCounts.uncommitted,
    toPush: toPush + otherCounts.toPush,
    toPull: toPull + otherCounts.toPull,
    isGitRepository: isGitRepository || otherCounts.isGitRepository,
  );
}
