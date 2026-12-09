import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_agent_entity.dart';
import '../../../domain/dto/enums/sync_target_kind_enum.dart';

class SyncDetailAgentCard extends StatelessWidget {
  const SyncDetailAgentCard({
    super.key,
    required this.agent,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onOpenFile,
  });

  final SyncAgentEntity agent;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final ValueSetter<String> onOpenFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = agent.target;
    final isGroup = target.kind == SyncTargetKindEnum.group;
    final monospace = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
    );

    Widget label(String text) => Text(text, style: theme.textTheme.labelLarge);

    Widget fileLink(String path) => Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => onOpenFile(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            path,
            style: monospace?.copyWith(color: theme.colorScheme.primary),
          ),
        ),
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: onToggleExpanded,
            leading: Icon(
              isGroup ? Icons.workspaces_outline : Icons.smart_toy_outlined,
            ),
            title: Text(target.id),
            subtitle: Text(
              isGroup
                  ? '${context.l10n.one_agent_for_the_group}: '
                        '${target.projects.join(', ')}'
                  : agent.workingDirectory,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  label(context.l10n.starts_in),
                  SelectableText(agent.workingDirectory, style: monospace),
                  if (agent.addDirectories.isNotEmpty) ...[
                    label(context.l10n.attached_folders),
                    for (final directory in agent.addDirectories)
                      SelectableText(directory, style: monospace),
                  ],
                  if (agent.filesLoadedAtStart.isNotEmpty) ...[
                    label(context.l10n.loaded_at_start),
                    for (final path in agent.filesLoadedAtStart) fileLink(path),
                  ],
                  if (agent.filesToldToRead.isNotEmpty) ...[
                    label(context.l10n.told_to_read),
                    for (final path in agent.filesToldToRead) fileLink(path),
                  ],
                  label(context.l10n.instructions),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: SelectableText(agent.prompt, style: monospace),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
