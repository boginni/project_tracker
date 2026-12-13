import 'package:flutter/material.dart';
import 'markdown_diff_style.dart';
import 'markdown_line_widget.dart';

class UnifiedDiffTextWidget extends StatelessWidget {
  const UnifiedDiffTextWidget({
    super.key,
    required this.text,
    required this.background,
    required this.marker,
    required this.isInCode,
    this.style,
  });

  final String text;
  final Color? background;
  final String marker;

  /// Null when the source shows instead of the rendered Markdown.
  final bool? isInCode;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final isInCode = this.isInCode;

    return Container(
      color: background,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 14,
            child: Text(
              marker,
              style: markdownDiffMonoStyle.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: isInCode == null
                ? Text(
                    text.isEmpty ? ' ' : text,
                    style: markdownDiffMonoStyle.merge(style),
                  )
                : MarkdownLineWidget(text, overlay: style, inCode: isInCode),
          ),
        ],
      ),
    );
  }
}
