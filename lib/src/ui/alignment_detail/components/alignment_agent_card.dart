import 'package:app_design_system/app_design_system.dart';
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
    final agent = detail.agent;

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
                      LabeledLinesWidget(
                        label: context.l10n.starts_in,
                        lines: [agent.workingDirectory],
                      ),
                      if (agent.filesLoadedAtStart.isNotEmpty)
                        LabeledLinesWidget(
                          label: context.l10n.loaded_at_start,
                          lines: agent.filesLoadedAtStart,
                        ),
                      LabeledLinesWidget(
                        label: context.l10n.told_to_read,
                        lines: agent.filesToldToRead,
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
