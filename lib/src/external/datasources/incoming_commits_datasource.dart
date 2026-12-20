import 'dart:io';

import 'package:feature_git/feature_git.dart';

import '../formats/git_commits_format.dart';

// REFACTOR: belongs in feature_git's GitDatasource, next to unpushedCommits.
/// The commits on a branch's upstream that it doesn't have yet, as of the last
/// fetch.
class IncomingCommitsDatasource {
  const IncomingCommitsDatasource();

  Future<List<CommitEntity>> incomingCommits(
    String repositoryPath, {
    int limit = 50,
  }) async {
    final log = await Process.run('git', [
      'log',
      '--no-color',
      '--max-count=$limit',
      '--format=${GitCommitsFormat.format}',
      'HEAD..@{upstream}',
    ], workingDirectory: repositoryPath);

    return log.exitCode == 0
        ? const GitCommitsFormat().parse(log.stdout as String)
        : [];
  }
}
