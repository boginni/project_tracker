import 'package:feature_git/feature_git.dart';

/// `git log --format=`[format] lines.
class GitCommitsFormat {
  const GitCommitsFormat();

  static const format = '%h%x1f%an%x1f%cI%x1f%s';

  List<CommitEntity> parse(String output) => [
    for (final line in output.split('\n'))
      if (line.split('\x1f') case [
        final hash,
        final author,
        final committedAt,
        final subject,
      ])
        CommitEntity(
          hash: hash,
          subject: subject,
          author: author,
          committedAt: DateTime.tryParse(committedAt),
        ),
  ];
}
