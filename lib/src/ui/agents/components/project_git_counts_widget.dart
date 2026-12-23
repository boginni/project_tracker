import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_counts_entity.dart';
import 'git_count_widget.dart';

/// Uncommitted files, commits to push and commits to pull, as icons and
/// numbers.
class ProjectGitCountsWidget extends StatelessWidget {
  const ProjectGitCountsWidget({
    super.key,
    required this.git,
    required this.secretCount,
  });

  final GitCountsEntity git;
  final int secretCount;

  @override
  Widget build(BuildContext context) {
    if (git.isGitRepository == false) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      spacing: 16,
      children: [
        GitCountWidget(
          icon: Icons.edit_note,
          count: git.uncommitted,
          tooltip: context.l10n.uncommitted_work,
          color: colorScheme.primary,
        ),
        GitCountWidget(
          icon: Icons.arrow_upward,
          count: git.toPush,
          tooltip: context.l10n.local_commits,
          color: colorScheme.primary,
        ),
        GitCountWidget(
          icon: Icons.arrow_downward,
          count: git.toPull,
          tooltip: context.l10n.remote_commits,
          color: colorScheme.error,
        ),
        GitCountWidget(
          icon: Icons.key_outlined,
          count: secretCount,
          tooltip: context.l10n.secrets,
          color: colorScheme.tertiary,
        ),
      ],
    );
  }
}
