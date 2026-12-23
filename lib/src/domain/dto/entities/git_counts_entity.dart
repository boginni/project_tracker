import 'package:feature_git/feature_git.dart';

class GitCountsEntity {
  const GitCountsEntity({
    this.uncommitted = 0,
    this.toPush = 0,
    this.toPull = 0,
    this.isGitRepository = true,
    this.branches = const {},
    this.withoutRemote = 0,
    this.unpublished = 0,
  });

  factory GitCountsEntity.of(UnpushedCommitsEntity git) {
    final workingTree = git.workingTree;
    final isGitRepository = workingTree != null;
    final hasRemote = git.remoteName != null;
    final hasUpstream = workingTree?.hasUpstream ?? false;

    return GitCountsEntity(
      uncommitted: workingTree?.files.length ?? 0,
      toPush: git.commitCount,
      toPull: workingTree?.behind ?? 0,
      isGitRepository: isGitRepository,
      branches: {?workingTree?.branch},
      withoutRemote: isGitRepository && hasRemote == false ? 1 : 0,
      unpublished: hasRemote && hasUpstream == false ? 1 : 0,
    );
  }

  static const zero = GitCountsEntity(isGitRepository: false);

  final int uncommitted;
  final int toPush;
  final int toPull;
  final bool isGitRepository;

  final Set<String> branches;
  final int withoutRemote;
  final int unpublished;

  /// Whether the remote has commits this machine lacks, per [toPull].
  ///
  /// QUIRK: it only counts what the last fetch brought.
  bool get isOutOfSync => toPull > 0;

  GitCountsEntity operator +(GitCountsEntity otherCounts) => GitCountsEntity(
    uncommitted: uncommitted + otherCounts.uncommitted,
    toPush: toPush + otherCounts.toPush,
    toPull: toPull + otherCounts.toPull,
    isGitRepository: isGitRepository || otherCounts.isGitRepository,
    branches: {...branches, ...otherCounts.branches},
    withoutRemote: withoutRemote + otherCounts.withoutRemote,
    unpublished: unpublished + otherCounts.unpublished,
  );
}
