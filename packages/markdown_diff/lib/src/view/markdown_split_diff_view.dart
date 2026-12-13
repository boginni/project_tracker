import 'package:flutter/material.dart';

import '../diff/diff_stats_entity.dart';
import '../diff/display_row_entity.dart';
import '../diff/myers_text_diff_format.dart';
import '../diff/text_diff_format.dart';
import 'code_lines_entity.dart';
import 'diff_side_header_widget.dart';
import 'markdown_diff_store.dart';
import 'markdown_diff_labels_entity.dart';
import 'markdown_diff_style.dart';
import 'markdown_diff_toolbar_component.dart';
import 'split_diff_row_widget.dart';

class MarkdownSplitDiffView extends StatelessWidget {
  const MarkdownSplitDiffView({
    super.key,
    required this.oldText,
    required this.newText,
    required this.controller,
    this.oldTitle,
    this.newTitle,
    this.labels = const MarkdownDiffLabelsEntity(),
    this.differ = const MyersTextDiffFormat(),
    this.toolbarActions = const [],
  });

  final String oldText;
  final String newText;
  final MarkdownDiffStore controller;
  final String? oldTitle;
  final String? newTitle;
  final MarkdownDiffLabelsEntity labels;
  final TextDiffFormat differ;
  final List<Widget> toolbarActions;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final rows = controller.rowsFor(oldText, newText, differ);

        if (rows == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final stats = DiffStatsEntity.fromRows(rows);
        final theme = Theme.of(context);
        final display = controller.isChangesOnly
            ? foldUnchanged(rows, expanded: controller.expandedFolds)
            : [for (final row in rows) LineRowEntity(row)];
        final code = controller.isRendered ? CodeLinesEntity.of(rows) : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MarkdownDiffToolbarComponent(
              store: controller,
              stats: stats,
              labels: labels,
              actions: toolbarActions,
            ),
            if (oldTitle != null || newTitle != null) ...[
              const Divider(height: 1),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: DiffSideHeaderWidget(oldTitle ?? '')),
                    const VerticalDivider(width: 1),
                    Expanded(child: DiffSideHeaderWidget(newTitle ?? '')),
                  ],
                ),
              ),
            ],
            const Divider(height: 1),
            SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final displayRow in display)
                    switch (displayRow) {
                      LineRowEntity(:final row) => SplitDiffRowWidget(
                        row,
                        code: code,
                      ),
                      FoldRowEntity(:final hidden, :final id) => InkWell(
                        onTap: () => controller.expandFold(id),
                        child: Container(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          alignment: Alignment.center,
                          child: Text(
                            labels.unchangedLines(hidden.length),
                            style: markdownDiffMonoStyle.copyWith(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    },
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
