import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import 'project_fact_widget.dart';

/// The branch of [tree], its changes, and how it stands with [remoteUrl].
class ProjectGitFactsWidget extends StatelessWidget {
  const ProjectGitFactsWidget({
    super.key,
    required this.tree,
    required this.remoteUrl,
  });

  final WorkingTreeEntity tree;
  final String? remoteUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ProjectFactWidget(icon: Icons.commit, text: tree.branch),
        if (tree.files.isNotEmpty)
          ProjectFactWidget(
            icon: Icons.edit_note,
            text: context.l10n.x_changed(tree.files.length),
            color: colorScheme.tertiary,
          ),
        if (tree.ahead > 0)
          ProjectFactWidget(
            icon: Icons.arrow_upward,
            text: '${tree.ahead}',
          ),
        if (tree.behind > 0)
          ProjectFactWidget(
            icon: Icons.sync_problem,
            text: context.l10n.out_of_sync_x_behind(tree.behind),
            color: colorScheme.error,
          ),
        if (remoteUrl == null)
          ProjectFactWidget(
            icon: Icons.cloud_off_outlined,
            text: context.l10n.no_remote,
            color: colorScheme.error,
          )
        else if (tree.hasUpstream == false && tree.isDetached == false)
          ProjectFactWidget(
            icon: Icons.cloud_upload_outlined,
            text: context.l10n.branch_not_published,
            color: colorScheme.tertiary,
          ),
      ],
    );
  }
}
