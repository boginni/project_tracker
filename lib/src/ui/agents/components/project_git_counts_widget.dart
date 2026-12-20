import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import 'git_count_widget.dart';

/// Uncommitted files, commits to push and commits to pull, as icons and
/// numbers.
class ProjectGitCountsWidget extends StatelessWidget {
  const ProjectGitCountsWidget({super.key, required this.git});

  final UnpushedCommitsEntity git;

  @override
  Widget build(BuildContext context) {
    final workingTree = git.workingTree;

    if (workingTree == null) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      spacing: 16,
      children: [
        GitCountWidget(
          icon: Icons.edit_note,
          count: workingTree.files.length,
          tooltip: context.l10n.uncommitted_work,
          color: colorScheme.primary,
        ),
        GitCountWidget(
          icon: Icons.arrow_upward,
          count: git.commitCount,
          tooltip: context.l10n.local_commits,
          color: colorScheme.primary,
        ),
        GitCountWidget(
          icon: Icons.arrow_downward,
          count: workingTree.behind,
          tooltip: context.l10n.remote_commits,
          color: colorScheme.error,
        ),
      ],
    );
  }
}
