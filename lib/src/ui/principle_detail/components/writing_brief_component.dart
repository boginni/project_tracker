import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../../domain/dto/entities/principle_writing_brief_entity.dart';

class WritingBriefComponent extends StatelessWidget {
  const WritingBriefComponent({
    super.key,
    required this.brief,
    required this.isRulesExpanded,
    required this.onToggleRules,
  });

  final PrincipleWritingBriefEntity brief;
  final bool isRulesExpanded;
  final VoidCallback onToggleRules;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(context.l10n.exactly_what_the_agent_is_sent),
          LabeledLinesWidget(
            label: context.l10n.starts_in,
            lines: [
              brief.agent.workingDirectory,
            ],
          ),
          if (brief.agent.filesLoadedAtStart.isNotEmpty)
            LabeledLinesWidget(
              label: context.l10n.loaded_at_start,
              lines: brief.agent.filesLoadedAtStart,
            ),
          LabeledLinesWidget(
            label: context.l10n.told_to_read,
            lines: brief.agent.filesToldToRead,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                context.l10n.instructions,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              CodeBlockWidget(text: brief.agent.prompt),
            ],
          ),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  title: Text(context.l10n.writing_rules),
                  subtitle: Text(brief.writingRulesPath),
                  trailing: Icon(
                    isRulesExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onTap: onToggleRules,
                ),
                if (isRulesExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: MarkdownBody(
                      data: brief.writingRules.isEmpty
                          ? '—'
                          : brief.writingRules,
                      selectable: true,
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
