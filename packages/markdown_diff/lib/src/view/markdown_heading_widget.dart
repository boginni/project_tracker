import 'package:flutter/material.dart';
import 'inline_markdown_widget.dart';

class MarkdownHeadingWidget extends StatelessWidget {
  const MarkdownHeadingWidget({
    super.key,
    required this.level,
    required this.text,
    this.overlay,
  });

  final int level;
  final String text;
  final TextStyle? overlay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = switch (level) {
      1 => textTheme.headlineSmall,
      2 => textTheme.titleLarge,
      3 => textTheme.titleMedium,
      _ => textTheme.titleSmall,
    }!;

    return Padding(
      padding: EdgeInsets.only(top: level <= 2 ? 6 : 3, bottom: 2),
      child: InlineMarkdownWidget(
        source: text,
        style: style.copyWith(fontWeight: FontWeight.w700).merge(overlay),
      ),
    );
  }
}
