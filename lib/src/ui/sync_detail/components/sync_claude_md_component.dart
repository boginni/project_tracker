import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/claude_md_suggestion_entity.dart';
import '../../../domain/dto/enums/claude_md_suggestion_status_enum.dart';

class SyncClaudeMdComponent extends StatelessWidget {
  const SyncClaudeMdComponent({
    super.key,
    required this.suggestion,
    required this.diffController,
    required this.onApply,
    required this.onDiscard,
  });

  final ClaudeMdSuggestionEntity suggestion;
  final MarkdownDiffStore diffController;
  final VoidCallback onApply;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Row(
          spacing: 8,
          children: [
            Text(
              context.l10n.suggested_claude_md,
              style: theme.textTheme.titleSmall,
            ),
            switch (suggestion.status) {
              ClaudeMdSuggestionStatusEnum.pending => const SizedBox.shrink(),
              ClaudeMdSuggestionStatusEnum.applied => StatusChipWidget(
                label: context.l10n.applied,
                tone: StatusToneEnum.positive,
                icon: Icons.check,
              ),
              ClaudeMdSuggestionStatusEnum.discarded => StatusChipWidget(
                label: context.l10n.discarded,
                tone: StatusToneEnum.neutral,
              ),
            },
          ],
        ),
        if (suggestion.summary.isNotEmpty) SelectableText(suggestion.summary),
        if (suggestion.isPending)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: MarkdownSplitDiffView(
                oldText: suggestion.current,
                newText: suggestion.suggested,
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
            ),
          ),
      ],
    );
  }
}
