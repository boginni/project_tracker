import 'package:flutter/material.dart';
import 'inline_spans.dart';
import 'markdown_diff_colors.dart';

class InlineMarkdownWidget extends StatelessWidget {
  const InlineMarkdownWidget({
    super.key,
    required this.source,
    required this.style,
  });

  final String source;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: inlineSpans(
          source,
          MarkdownDiffColors.of(context).code,
          linkColor: Theme.of(context).colorScheme.primary,
        ),
      ),
      style: style,
    );
  }
}
