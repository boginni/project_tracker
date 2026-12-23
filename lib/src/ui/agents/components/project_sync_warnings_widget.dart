import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_counts_entity.dart';
import 'project_sync_warning_chip_widget.dart';

/// The ways [git] is out of step with its remote.
class ProjectSyncWarningsWidget extends StatelessWidget {
  const ProjectSyncWarningsWidget({
    super.key,
    required this.git,
    required this.isGroup,
    required this.onOpenRemotes,
  });

  final GitCountsEntity git;
  final bool isGroup;
  final VoidCallback? onOpenRemotes;

  static const height = 24.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      child: Row(
        spacing: 6,
        children: [
          if (git.withoutRemote > 0)
            ProjectSyncWarningChipWidget(
              icon: Icons.cloud_off_outlined,
              text: isGroup
                  ? l10n.x_without_remote(git.withoutRemote)
                  : l10n.no_remote,
              tooltip: l10n.no_remote_it_cant_be_cloned_on_another_machine,
              color: colorScheme.error,
              onPressed: onOpenRemotes,
            ),
          if (git.unpublished > 0)
            ProjectSyncWarningChipWidget(
              icon: Icons.cloud_upload_outlined,
              text: isGroup
                  ? l10n.x_not_published(git.unpublished)
                  : l10n.branch_not_published,
              tooltip: l10n.the_branch_was_never_pushed_to_its_remote,
              color: colorScheme.tertiary,
            ),
          if (git.isOutOfSync)
            ProjectSyncWarningChipWidget(
              icon: Icons.sync_problem,
              text: l10n.out_of_sync,
              tooltip: l10n.the_remote_has_x_commits_this_machine_doesnt(
                git.toPull,
              ),
              color: colorScheme.error,
            ),
        ],
      ),
    );
  }
}
