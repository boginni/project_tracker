import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/formats/git_commits_format.dart';

void main() {
  test(
    'given git log lines when parsing then each becomes a commit and broken lines are skipped',
    () {
      final commits = const GitCommitsFormat().parse(
        'abc123\x1fAna\x1f2026-12-18T10:00:00+00:00\x1fFix the dock\n'
        'broken line\n'
        'def456\x1fBia\x1fnot a date\x1fAdd broadcast\n',
      );

      expect(commits.map((commit) => commit.hash), ['abc123', 'def456']);
      expect(commits.first.subject, 'Fix the dock');
      expect(commits.first.committedAt, DateTime.utc(2026, 12, 18, 10));
      expect(commits.last.committedAt, isNull);
    },
  );
}
