import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../../domain/dto/entities/alignment_detail_entity.dart';

class AlignmentAgentCard extends StatelessWidget {
  const AlignmentAgentCard({
    super.key,
    required this.detail,
    required this.isAgentExpanded,
    required this.isProcedureExpanded,
    required this.onToggleAgent,
    required this.onToggleProcedure,
  });

  final AlignmentDetailEntity detail;
  final bool isAgentExpanded;
  final bool isProcedureExpanded;
  final VoidCallback onToggleAgent;
  final VoidCallback onToggleProcedure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final agent = detail.agent;
    const monospace = TextStyle(fontFamily: 'monospace', fontSize: 12.5);

    Widget section(String label, List<String> lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        for (final line in lines) SelectableText(line, style: monospace),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                onTap: onToggleAgent,
                leading: const Icon(Icons.smart_toy_outlined),
                title: Text(context.l10n.what_the_agent_gets),
                trailing: Icon(
                  isAgentExpanded ? Icons.expand_less : Icons.expand_more,
                ),
              ),
              if (isAgentExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      section(context.l10n.starts_in, [agent.workingDirectory]),
                      if (agent.filesLoadedAtStart.isNotEmpty)
                        section(
                          context.l10n.loaded_at_start,
                          agent.filesLoadedAtStart,
                        ),
                      section(context.l10n.told_to_read, agent.filesToldToRead),
                      Text(
                        context.l10n.instructions,
                        style: theme.textTheme.labelLarge,
                      ),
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
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                onTap: onToggleProcedure,
                leading: const Icon(Icons.rule),
                title: Text(context.l10n.procedure_the_agent_follows),
                subtitle: Text(detail.procedurePath),
                trailing: Icon(
                  isProcedureExpanded ? Icons.expand_less : Icons.expand_more,
                ),
              ),
              if (isProcedureExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: MarkdownBody(
                    data: detail.procedure.isEmpty ? '—' : detail.procedure,
                    selectable: true,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
