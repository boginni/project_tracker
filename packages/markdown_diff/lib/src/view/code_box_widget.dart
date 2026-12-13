import 'package:flutter/material.dart';
import 'markdown_diff_colors.dart';

class CodeBoxWidget extends StatelessWidget {
  const CodeBoxWidget({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: MarkdownDiffColors.of(context).code,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: child,
    );
  }
}
