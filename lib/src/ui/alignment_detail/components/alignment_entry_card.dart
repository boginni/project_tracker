import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../../domain/dto/enums/agent_session_status_enum.dart';
import '../../../domain/dto/entities/alignment_entry_entity.dart';
import 'alignment_verdict_widget.dart';

class AlignmentEntryCard extends StatelessWidget {
  const AlignmentEntryCard({
    super.key,
    required this.entry,
    required this.isExpanded,
    required this.onToggle,
    this.agentStatus,
    required this.onOpenPrinciple,
  });

  final AgentSessionStatusEnum? agentStatus;
  final AlignmentEntryEntity entry;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback onOpenPrinciple;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final result = entry.result;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: onToggle,
            title: Text(entry.title),
            subtitle: result == null || result.summary.isEmpty
                ? null
                : Text(
                    result.summary,
                    maxLines: isExpanded ? null : 2,
                    overflow: isExpanded ? null : TextOverflow.ellipsis,
                  ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                AlignmentVerdictWidget(
                  result: result,
                  agentStatus: agentStatus,
                ),
                Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (isExpanded && result != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (result.evidence.isNotEmpty) ...[
                    Text(context.l10n.evidence, style: textTheme.titleSmall),

                    for (final quote in result.evidence)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: theme.colorScheme.outline,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: SelectableText(quote),
                        ),
                      ),
                  ],
                  if (result.problems.isNotEmpty) ...[
                    Text(context.l10n.problems, style: textTheme.titleSmall),

                    for (final problem in result.problems)
                      SelectableText('• $problem'),
                  ],
                  if (result.suggestion.isNotEmpty) ...[
                    Text(
                      context.l10n.suggested_wording,
                      style: textTheme.titleSmall,
                    ),
                    MarkdownBody(data: result.suggestion, selectable: true),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onOpenPrinciple,
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text(context.l10n.open_principle),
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
