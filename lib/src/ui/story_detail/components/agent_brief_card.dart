import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_agent_entity.dart';

class AgentBriefCard extends StatelessWidget {
  const AgentBriefCard({
    super.key,
    required this.agent,
    required this.isExpanded,
    required this.onToggle,
    required this.onOpenFile,
  });

  final WorkspaceAgentEntity agent;
  final bool isExpanded;
  final VoidCallback onToggle;
  final ValueSetter<String> onOpenFile;

  @override
  Widget build(BuildContext context) {
    final brief = agent.brief;
    final theme = Theme.of(context);
    final mono = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: onToggle,
            leading: const Icon(Icons.smart_toy_outlined),
            title: Text(context.l10n.what_the_agent_gets),
            subtitle: Text(agent.name),
            trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(context.l10n.starts_in_x(brief.workingDirectory)),

                  for (final directory in brief.addDirectories)
                    Text(context.l10n.attached_x(directory), style: mono),

                  for (final file in brief.filesToldToRead)
                    InkWell(
                      onTap: () => onOpenFile(file),
                      child: Text(context.l10n.reads_x(file), style: mono),
                    ),

                  SelectableText(brief.prompt, style: mono),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
