import 'package:flutter/material.dart';
import 'bullet_dot_widget.dart';
import 'code_box_widget.dart';
import 'inline_markdown_widget.dart';
import 'markdown_diff_style.dart';
import 'markdown_heading_widget.dart';
import 'markdown_list_item_widget.dart';
import 'markdown_table_row_widget.dart';

class MarkdownLineWidget extends StatelessWidget {
  const MarkdownLineWidget(
    this.text, {
    super.key,
    this.inCode = false,
    this.overlay,
  });

  final String text;
  final bool inCode;

  final TextStyle? overlay;

  static final _heading = RegExp(r'^(#{1,6})\s+(.*?)\s*#*\s*$');
  static final _bullet = RegExp(r'^(\s*)[-*+]\s+(.*)$');
  static final _task = RegExp(r'^\[([ xX])\]\s+(.*)$');
  static final _ordered = RegExp(r'^(\s*)(\d+)[.)]\s+(.*)$');
  static final _quote = RegExp(r'^\s*>\s?(.*)$');
  static final _rule = RegExp(r'^\s*([-*_])(\s*\1){2,}\s*$');
  static final _tableSeparator = RegExp(
    r'^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.textTheme.bodyMedium!.copyWith(height: 1.45);

    if (inCode) {
      if (text.trimLeft().startsWith('```')) {
        return const CodeBoxWidget(child: SizedBox(height: 4));
      }

      return CodeBoxWidget(
        child: Text(
          text.isEmpty ? ' ' : text,
          style: markdownDiffMonoStyle.merge(overlay),
        ),
      );
    }

    final trimmed = text.trim();

    if (trimmed.isEmpty) return const SizedBox(height: 10);

    if (_rule.hasMatch(text)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Divider(height: 1),
      );
    }

    final heading = _heading.firstMatch(text);

    if (heading != null) {
      return MarkdownHeadingWidget(
        level: heading.group(1)!.length,
        text: heading.group(2)!,
        overlay: overlay,
      );
    }

    if (_tableSeparator.hasMatch(text) && text.contains('|')) {
      return Divider(height: 1, color: theme.colorScheme.outlineVariant);
    }

    if (trimmed.startsWith('|') &&
        trimmed.endsWith('|') &&
        trimmed.length > 1) {
      return MarkdownTableRowWidget(
        cells: trimmed.substring(1, trimmed.length - 1).split('|'),
        style: base.merge(overlay),
      );
    }

    final quote = _quote.firstMatch(text);

    if (quote != null) {
      return Container(
        padding: const EdgeInsets.only(left: 10),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: theme.colorScheme.outline, width: 3),
          ),
        ),
        child: InlineMarkdownWidget(
          source: quote.group(1)!,
          style: base.copyWith(fontStyle: FontStyle.italic).merge(overlay),
        ),
      );
    }

    final bullet = _bullet.firstMatch(text);

    if (bullet != null) {
      final indent = _indentOf(bullet.group(1)!);
      final task = _task.firstMatch(bullet.group(2)!);
      final Widget marker = task != null
          ? Icon(
              task.group(1) == ' '
                  ? Icons.check_box_outline_blank
                  : Icons.check_box,
              size: 15,
              color: overlay?.color,
            )
          : BulletDotWidget(
              filled: indent.isEven,
              color: overlay?.color ?? base.color!,
            );

      return MarkdownListItemWidget(
        indent: indent,
        marker: marker,
        child: InlineMarkdownWidget(
          source: task?.group(2) ?? bullet.group(2)!,
          style: base.merge(overlay),
        ),
      );
    }

    final ordered = _ordered.firstMatch(text);

    if (ordered != null) {
      return MarkdownListItemWidget(
        indent: _indentOf(ordered.group(1)!),
        marker: Text('${ordered.group(2)}.', style: base.merge(overlay)),
        child: InlineMarkdownWidget(
          source: ordered.group(3)!,
          style: base.merge(overlay),
        ),
      );
    }

    return InlineMarkdownWidget(source: trimmed, style: base.merge(overlay));
  }

  static int _indentOf(String spaces) =>
      spaces.replaceAll('\t', '    ').length ~/ 2;
}
