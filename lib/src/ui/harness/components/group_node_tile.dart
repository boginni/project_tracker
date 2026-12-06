import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/dto/entities/tracked_project_entity.dart';
import 'project_chips_widget.dart';

class GroupNodeTile extends StatelessWidget {
  const GroupNodeTile({
    super.key,
    required this.node,
    required this.onOpenClaudeMd,
    required this.onAskClaude,
    required this.onTapProject,
  });

  final GroupNodeEntity node;
  final VoidCallback onOpenClaudeMd;
  final VoidCallback onAskClaude;
  final ValueSetter<TrackedProjectEntity> onTapProject;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              children: [
                const Icon(Icons.workspaces_outline, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(node.group.name, style: textTheme.titleMedium),
                ),
                Text(
                  context.l10n.x_projects(node.projects.length),
                  style: textTheme.labelMedium,
                ),
                IconButton(
                  tooltip: context.l10n.open_claude_md,
                  onPressed: onOpenClaudeMd,
                  icon: const Icon(Icons.description_outlined),
                ),
                IconButton(
                  tooltip: context.l10n.ask_claude_with_whole_group,
                  onPressed: node.projects.isEmpty ? null : onAskClaude,
                  icon: const Icon(Icons.auto_awesome),
                ),
              ],
            ),
            ProjectChipsWidget(projects: node.projects, onTap: onTapProject),
          ],
        ),
      ),
    );
  }
}
