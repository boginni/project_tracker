import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/entities/principle_suggestion_entity.dart';

class PrincipleSuggestionComponent extends StatelessWidget {
  const PrincipleSuggestionComponent({
    super.key,
    required this.principle,
    required this.suggestion,
    required this.diffController,
    required this.onApply,
    required this.onDiscard,
  });

  final HarnessPrincipleEntity principle;
  final PrincipleSuggestionEntity suggestion;
  final MarkdownDiffStore diffController;
  final VoidCallback onApply;
  final VoidCallback onDiscard;

  String _documentOf(
    BuildContext context, {
    required String title,
    required String statement,
    required String explanation,
    required String implementation,
    required String exceptions,
  }) {
    String part(String heading, String body) =>
        body.trim().isEmpty ? '' : '\n## $heading\n\n${body.trim()}\n';

    return '# $title\n'
        '${part(context.l10n.you_said, statement)}'
        '${part(context.l10n.why_it_exists, explanation)}'
        '${part(context.l10n.where_claude_md_reflects_it, implementation)}'
        '${part(context.l10n.exceptions, exceptions)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    String orCurrent(String suggestedText, String currentText) =>
        suggestedText.trim().isEmpty ? currentText : suggestedText;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(Icons.auto_fix_high, color: theme.colorScheme.primary),
                Text(
                  context.l10n.suggested_writing,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            if (suggestion.summary.isNotEmpty)
              SelectableText(suggestion.summary),
            MarkdownSplitDiffView(
              oldText: _documentOf(
                context,
                title: principle.title,
                statement: principle.statement,
                explanation: principle.explanation,
                implementation: principle.implementation,
                exceptions: principle.exceptions,
              ),
              newText: _documentOf(
                context,
                title: orCurrent(suggestion.title, principle.title),
                statement: orCurrent(suggestion.statement, principle.statement),
                explanation: orCurrent(
                  suggestion.explanation,
                  principle.explanation,
                ),
                implementation: orCurrent(
                  suggestion.implementation,
                  principle.implementation,
                ),
                exceptions: suggestion.exceptions,
              ),
              controller: diffController,
              oldTitle: context.l10n.current,
              newTitle: context.l10n.suggested,
              labels: MarkdownDiffLabelsEntity(
                rendered: context.l10n.rendered,
                source: context.l10n.source,
                changesOnly: context.l10n.changes_only,
                identical: context.l10n.identical,
                emptyDocument: context.l10n.empty_document,
                unchangedLines: context.l10n.x_unchanged_lines,
              ),
              toolbarActions: [
                FilledButton.icon(
                  onPressed: onApply,
                  icon: const Icon(Icons.check),
                  label: Text(context.l10n.apply),
                ),
                TextButton(
                  onPressed: onDiscard,
                  child: Text(context.l10n.discard),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
