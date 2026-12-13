import 'package:app_design_system/app_design_system.dart';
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
    final target = agent.target;
    final isGroup = target.kind == SyncTargetKindEnum.group;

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
                  LabeledLinesWidget(
                    label: context.l10n.starts_in,
                    lines: [agent.workingDirectory],
                  ),
                  if (agent.addDirectories.isNotEmpty)
                    LabeledLinesWidget(
                      label: context.l10n.attached_folders,
                      lines: agent.addDirectories,
                    ),
                  if (agent.filesLoadedAtStart.isNotEmpty)
                    LabeledLinesWidget(
                      label: context.l10n.loaded_at_start,
                      lines: agent.filesLoadedAtStart,
                      onTapLine: onOpenFile,
                    ),
                  if (agent.filesToldToRead.isNotEmpty)
                    LabeledLinesWidget(
                      label: context.l10n.told_to_read,
                      lines: agent.filesToldToRead,
                      onTapLine: onOpenFile,
                    ),
                  Text(
                    context.l10n.instructions,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  CodeBlockWidget(text: agent.prompt),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
