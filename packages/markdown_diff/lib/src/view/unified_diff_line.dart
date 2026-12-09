import 'package:flutter/material.dart';
import '../diff/diff_row.dart';
import '../diff/diff_row_type_enum.dart';
import 'markdown_diff_colors.dart';
import 'markdown_diff_labels.dart';
import 'markdown_diff_style.dart';
import 'markdown_line.dart';

class UnifiedDiffLine extends StatelessWidget {
  const UnifiedDiffLine({
    super.key,
    required this.row,
    required this.showRemoved,
    this.code,
  });

  final DiffRow row;
  final bool showRemoved;

  final CodeLines? code;

  @override
  Widget build(BuildContext context) {
    final colors = MarkdownDiffColors.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget line(
      String text,
      Color? background,
      String marker, {
      TextStyle? style,
      bool left = false,
    }) => Container(
      color: background,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 14,
            child: Text(
              marker,
              style: markdownDiffMonoStyle.copyWith(color: muted),
            ),
          ),
          Expanded(
            child: code == null
                ? Text(
                    text.isEmpty ? ' ' : text,
                    style: markdownDiffMonoStyle.merge(style),
                  )
                : MarkdownLine(
                    text,
                    overlay: style,
                    inCode: left
                        ? code!.left.contains(row.leftNumber)
                        : code!.right.contains(row.rightNumber),
                  ),
          ),
        ],
      ),
    );

    final removedStyle = TextStyle(
      color: colors.removedText,
      decoration: TextDecoration.lineThrough,
      decorationColor: colors.removedText.withValues(alpha: 0.6),
    );

    return switch (row.type) {
      DiffRowTypeEnum.equal => line(row.right!, null, ''),
      DiffRowTypeEnum.added => line(row.right!, colors.added, '+'),
      DiffRowTypeEnum.removed => line(
        row.left!,
        colors.removed,
        '−',
        style: removedStyle,
        left: true,
      ),
      DiffRowTypeEnum.modified => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showRemoved)
            line(
              row.left!,
              colors.removed,
              '−',
              style: removedStyle,
              left: true,
            ),
          line(
            row.right!,
            showRemoved ? colors.added : colors.modified,
            showRemoved ? '+' : '~',
          ),
        ],
      ),
    };
  }
}

class FoldLine extends StatelessWidget {
  const FoldLine({
    super.key,
    required this.count,
    required this.onTap,
    this.labels = const MarkdownDiffLabels(),
  });

  final int count;
  final VoidCallback onTap;
  final MarkdownDiffLabels labels;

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
