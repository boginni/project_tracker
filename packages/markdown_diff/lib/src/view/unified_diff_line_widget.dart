import 'package:flutter/material.dart';
import '../diff/diff_row_entity.dart';
import '../diff/diff_row_type_enum.dart';
import 'code_lines_entity.dart';
import 'markdown_diff_colors.dart';
import 'markdown_diff_labels_entity.dart';
import 'markdown_diff_style.dart';
import 'unified_diff_text_widget.dart';

class UnifiedDiffLineWidget extends StatelessWidget {
  const UnifiedDiffLineWidget({
    super.key,
    required this.row,
    required this.showRemoved,
    this.code,
  });

  final DiffRowEntity row;
  final bool showRemoved;

  final CodeLinesEntity? code;

  @override
  Widget build(BuildContext context) {
    final colors = MarkdownDiffColors.of(context);

    final removedStyle = TextStyle(
      color: colors.removedText,
      decoration: TextDecoration.lineThrough,
      decorationColor: colors.removedText.withValues(alpha: 0.6),
    );

    return switch (row.type) {
      DiffRowTypeEnum.equal => UnifiedDiffTextWidget(
        text: row.right!,
        background: null,
        marker: '',
        isInCode: code?.newNumbers.contains(row.rightNumber),
      ),
      DiffRowTypeEnum.added => UnifiedDiffTextWidget(
        text: row.right!,
        background: colors.added,
        marker: '+',
        isInCode: code?.newNumbers.contains(row.rightNumber),
      ),
      DiffRowTypeEnum.removed => UnifiedDiffTextWidget(
        text: row.left!,
        background: colors.removed,
        marker: '−',
        isInCode: code?.oldNumbers.contains(row.leftNumber),
        style: removedStyle,
      ),
      DiffRowTypeEnum.modified => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showRemoved)
            UnifiedDiffTextWidget(
              text: row.left!,
              background: colors.removed,
              marker: '−',
              isInCode: code?.oldNumbers.contains(row.leftNumber),
              style: removedStyle,
            ),
          UnifiedDiffTextWidget(
            text: row.right!,
            background: showRemoved ? colors.added : colors.modified,
            marker: showRemoved ? '+' : '~',
            isInCode: code?.newNumbers.contains(row.rightNumber),
          ),
        ],
      ),
    };
  }
}

class FoldLineWidget extends StatelessWidget {
  const FoldLineWidget({
    super.key,
    required this.count,
    required this.onTap,
    this.labels = const MarkdownDiffLabelsEntity(),
  });

  final int count;
  final VoidCallback onTap;
  final MarkdownDiffLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          labels.unchangedLines(count),
          style: markdownDiffMonoStyle.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 11.5,
          ),
        ),
      ),
    );
  }
}
