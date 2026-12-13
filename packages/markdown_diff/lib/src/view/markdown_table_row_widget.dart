import 'package:flutter/material.dart';
import 'inline_markdown_widget.dart';

class MarkdownTableRowWidget extends StatelessWidget {
  const MarkdownTableRowWidget({
    super.key,
    required this.cells,
    required this.style,
  });

  final List<String> cells;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final cell in cells)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InlineMarkdownWidget(source: cell.trim(), style: style),
            ),
          ),
      ],
    );
  }
}
