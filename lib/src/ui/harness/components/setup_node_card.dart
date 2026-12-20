import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/dto/entities/tracked_project_entity.dart';
import 'group_node_tile.dart';
import 'project_chips_widget.dart';

class SetupNodeCard extends StatelessWidget {
  const SetupNodeCard({
    super.key,
    required this.node,
    required this.onOpenFile,
    required this.onOpenInAndroidStudio,
    required this.onAskClaude,
    required this.onAskClaudeWithGroup,
    required this.onTapProject,
  });

  final SetupNodeEntity node;
  final ValueSetter<String> onOpenFile;
  final VoidCallback onOpenInAndroidStudio;
  final VoidCallback onAskClaude;
  final ValueSetter<GroupNodeEntity> onAskClaudeWithGroup;
  final ValueSetter<TrackedProjectEntity> onTapProject;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final setup = node.setup;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              children: [
                const Icon(Icons.account_tree_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(setup.name, style: textTheme.titleLarge),
                      SelectableText(
                        setup.templateDirectory,
                        style: textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.open_claude_md,
                  onPressed: () => onOpenFile(setup.claudeMdPath),
                  icon: const Icon(Icons.description_outlined),
                ),
                IconButton(
                  tooltip: context.l10n.ask_claude_here,
                  onPressed: onAskClaude,
                  icon: const Icon(Icons.auto_awesome),
                ),
                IconButton(
                  tooltip: context.l10n.open_in_android_studio,
                  onPressed: onOpenInAndroidStudio,
                  icon: const Icon(Icons.android),
                ),
              ],
            ),

            for (final group in node.groups)
              GroupNodeTile(
                node: group,
                onOpenClaudeMd: () => onOpenFile(group.group.claudeMdPath),
                onAskClaude: () => onAskClaudeWithGroup(group),
                onTapProject: onTapProject,
              ),

            if (node.projects.isNotEmpty)
              ProjectChipsWidget(projects: node.projects, onTap: onTapProject),
          ],
        ),
      ),
    );
  }
}
