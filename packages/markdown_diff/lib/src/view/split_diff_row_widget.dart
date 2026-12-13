import 'package:flutter/material.dart';

import '../diff/diff_row_entity.dart';
import '../diff/diff_row_type_enum.dart';
import '../diff/inline_change.dart';
import 'code_lines_entity.dart';
import 'markdown_diff_colors.dart';
import 'split_diff_cell_widget.dart';

class SplitDiffRowWidget extends StatelessWidget {
  const SplitDiffRowWidget(this.row, {super.key, this.code});
  final DiffRowEntity row;

  final CodeLinesEntity? code;

  @override
  Widget build(BuildContext context) {
    final colors = MarkdownDiffColors.of(context);
    final oldBackground = switch (row.type) {
      DiffRowTypeEnum.equal || DiffRowTypeEnum.added => null,
      DiffRowTypeEnum.removed || DiffRowTypeEnum.modified => colors.removed,
    };

    final newBackground = switch (row.type) {
      DiffRowTypeEnum.equal || DiffRowTypeEnum.removed => null,
      DiffRowTypeEnum.added || DiffRowTypeEnum.modified => colors.added,
    };

    List<InlineSpan>? leftSpans;
    List<InlineSpan>? rightSpans;

    if (row.type == DiffRowTypeEnum.modified && code == null) {
      final parts = inlineChange(row.left!, row.right!);

      leftSpans = _emphasisedSpans(parts.oldParts, colors.removedText);
      rightSpans = _emphasisedSpans(parts.newParts, colors.addedText);
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SplitDiffCellWidget(
              row.leftNumber,
              row.left,
              oldBackground,
              spans: leftSpans,
              rendered: code != null,
              inCode: code?.oldNumbers.contains(row.leftNumber) ?? false,
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: SplitDiffCellWidget(
              row.rightNumber,
              row.right,
              newBackground,
              spans: rightSpans,
              rendered: code != null,
              inCode: code?.newNumbers.contains(row.rightNumber) ?? false,
            ),
          ),
        ],
      ),
    );
  }

  static List<InlineSpan> _emphasisedSpans(List<String> parts, Color color) => [
    TextSpan(text: parts[0]),
    TextSpan(
      text: parts[1],
      style: TextStyle(
        backgroundColor: color.withValues(alpha: 0.25),
        fontWeight: FontWeight.w700,
      ),
    ),
    TextSpan(text: parts[2]),
  ];
}
