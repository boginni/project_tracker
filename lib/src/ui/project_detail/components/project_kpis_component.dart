import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_activity_entity.dart';
import 'project_kpi_widget.dart';

class ProjectKpisComponent extends StatelessWidget {
  const ProjectKpisComponent({
    super.key,
    required this.workspace,
    required this.onShowUncommitted,
    required this.onShowLocalCommits,
    required this.onShowRemoteCommits,
    required this.onShowSecrets,
  });

  final ProjectActivityEntity workspace;
  final VoidCallback onShowUncommitted;
  final VoidCallback onShowLocalCommits;
  final VoidCallback onShowRemoteCommits;
  final VoidCallback onShowSecrets;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: ProjectKpiWidget(
            count: workspace.uncommittedCount,
            label: context.l10n.uncommitted_work,
            icon: Icons.edit_note,
            onTap: onShowUncommitted,
          ),
        ),
        Expanded(
          child: ProjectKpiWidget(
            count: workspace.localCommitCount,
            label: context.l10n.local_commits,
            icon: Icons.arrow_upward,
            onTap: onShowLocalCommits,
          ),
        ),
        Expanded(
          child: ProjectKpiWidget(
            count: workspace.remoteCommitCount,
            label: context.l10n.remote_commits,
            icon: Icons.arrow_downward,
            isWarning: true,
            onTap: onShowRemoteCommits,
          ),
        ),
        Expanded(
          child: ProjectKpiWidget(
            count: workspace.secretPaths.length,
            label: context.l10n.secrets,
            icon: Icons.key_outlined,
            isDisabledWhenZero: true,
            onTap: onShowSecrets,
          ),
        ),
      ],
    );
  }
}
