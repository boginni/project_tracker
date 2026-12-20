import 'package:flutter/material.dart';

import 'markdown_diff_style.dart';
import 'markdown_line_widget.dart';

class SplitDiffCellWidget extends StatelessWidget {
  const SplitDiffCellWidget(
    this.number,
    this.text,
    this.background, {
    super.key,
    this.spans,
    this.rendered = false,
    this.inCode = false,
  });

  final int? number;
  final String? text;
  final Color? background;
  final List<InlineSpan>? spans;
  final bool rendered;
  final bool inCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = this.text;
    final Widget lineView;

    if (text == null) {
      lineView = const SizedBox.shrink();
    } else if (rendered) {
      lineView = MarkdownLineWidget(text, inCode: inCode);
    } else {
      lineView = Text.rich(
        TextSpan(children: spans ?? [TextSpan(text: text)]),
        style: markdownDiffMonoStyle,
      );
    }

    return Container(
      color: text == null
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25)
          : background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            padding: const EdgeInsets.only(right: 8),
            alignment: Alignment.topRight,
            child: Text(
              number?.toString() ?? '',
              style: markdownDiffMonoStyle.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.7,
                ),
              ),
            ),
          ),
          Expanded(
            child: lineView,
          ),
        ],
      ),
    );
  }
}
