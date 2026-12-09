import 'package:flutter/material.dart';
import '../diff/diff_row.dart';
import 'markdown_diff_colors.dart';
import 'markdown_diff_style.dart';

class CodeLines {
  const CodeLines._(this.left, this.right);

  final Set<int> left;
  final Set<int> right;

  factory CodeLines.of(List<DiffRow> rows) {
    final left = <int, String>{};
    final right = <int, String>{};
    for (final row in rows) {
      if (row.leftNumber != null) left[row.leftNumber!] = row.left!;
      if (row.rightNumber != null) right[row.rightNumber!] = row.right!;
    }
    return CodeLines._(_scan(left), _scan(right));
  }

  static Set<int> _scan(Map<int, String> lines) {
    final result = <int>{};
    var inCode = false;
    for (final n in lines.keys.toList()..sort()) {
      final isFence = lines[n]!.trimLeft().startsWith('```');
      if (inCode || isFence) result.add(n);
      if (isFence) inCode = !inCode;
    }
    return result;
  }
}

class MarkdownLine extends StatelessWidget {
  const MarkdownLine(this.text, {super.key, this.inCode = false, this.overlay});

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
        return _codeBox(context, const SizedBox(height: 4));
      }
      return _codeBox(
        context,
        Text(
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
      final level = heading.group(1)!.length;
      final style = switch (level) {
        1 => theme.textTheme.headlineSmall,
        2 => theme.textTheme.titleLarge,
        3 => theme.textTheme.titleMedium,
        _ => theme.textTheme.titleSmall,
      }!.copyWith(fontWeight: FontWeight.w700);
      return Padding(
        padding: EdgeInsets.only(top: level <= 2 ? 6 : 3, bottom: 2),
        child: _rich(context, heading.group(2)!, style),
      );
    }

    if (_tableSeparator.hasMatch(text) && text.contains('|')) {
      return Divider(height: 1, color: theme.colorScheme.outlineVariant);
    }
    if (trimmed.startsWith('|') &&
        trimmed.endsWith('|') &&
        trimmed.length > 1) {
      final cells = trimmed.substring(1, trimmed.length - 1).split('|');
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final cell in cells)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _rich(context, cell.trim(), base),
              ),
            ),
        ],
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
        child: _rich(
          context,
          quote.group(1)!,
          base.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }

    final bullet = _bullet.firstMatch(text);
    if (bullet != null) {
      final indent = _indent(bullet.group(1)!);
      final task = _task.firstMatch(bullet.group(2)!);
      final Widget marker = task != null
          ? Icon(
              task.group(1) == ' '
                  ? Icons.check_box_outline_blank
                  : Icons.check_box,
              size: 15,
              color: overlay?.color,
            )
          : _BulletDot(
              filled: indent.isEven,
              color: overlay?.color ?? base.color!,
            );
      return _listItem(
        context,
        indent,
        marker,
        task?.group(2) ?? bullet.group(2)!,
        base,
      );
    }

    final ordered = _ordered.firstMatch(text);
    if (ordered != null) {
      return _listItem(
        context,
        _indent(ordered.group(1)!),
        Text('${ordered.group(2)}.', style: base.merge(overlay)),
        ordered.group(3)!,
        base,
      );
    }

    return _rich(context, trimmed, base);
  }

  static int _indent(String spaces) =>
      spaces.replaceAll('\t', '    ').length ~/ 2;

  Widget _listItem(
    BuildContext context,
    int indent,
    Widget marker,
    String body,
    TextStyle base,
  ) => Padding(
    padding: EdgeInsets.only(left: 6.0 + indent * 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 20, child: Center(child: marker)),
        const SizedBox(width: 4),
        Expanded(child: _rich(context, body, base)),
      ],
    ),
  );

  Widget _codeBox(BuildContext context, Widget child) => Container(
    width: double.infinity,
    color: MarkdownDiffColors.of(context).code,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: child,
  );

  Widget _rich(BuildContext context, String source, TextStyle style) =>
      Text.rich(
        TextSpan(
          children: inlineSpans(
            source,
            MarkdownDiffColors.of(context).code,
            linkColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        style: style.merge(overlay),
      );
}

final _inline = RegExp(
  '`([^`]+)`'
  r'|\*\*(.+?)\*\*|__(.+?)__'
  '|~~(.+?)~~'
  r'|!\[([^\]]*)\]\([^)]*\)'
  r'|\[([^\]]+)\]\([^)]*\)'
  r'|\*(?!\s)(.+?)\*|(?<![A-Za-z0-9])_(?!\s)(.+?)_(?![A-Za-z0-9])',
);

List<InlineSpan> inlineSpans(
  String source,
  Color codeBackground, {
  Color linkColor = const Color(0xFF58A6FF),
}) {
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in _inline.allMatches(source)) {
    if (m.start > last) {
      spans.add(TextSpan(text: source.substring(last, m.start)));
    }
    if (m.group(1) != null) {
      spans.add(
        TextSpan(
          text: m.group(1),
          style: markdownDiffMonoStyle.copyWith(
            backgroundColor: codeBackground,
          ),
        ),
      );
    } else if ((m.group(2) ?? m.group(3)) != null) {
      spans.add(
        TextSpan(
          children: inlineSpans(
            m.group(2) ?? m.group(3)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    } else if (m.group(4) != null) {
      spans.add(
        TextSpan(
          children: inlineSpans(
            m.group(4)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: const TextStyle(decoration: TextDecoration.lineThrough),
        ),
      );
    } else if (m.group(5) != null) {
      spans.add(
        TextSpan(
          text: '[image${m.group(5)!.isEmpty ? '' : ': ${m.group(5)}'}]',
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    } else if (m.group(6) != null) {
      spans.add(
        TextSpan(
          children: inlineSpans(
            m.group(6)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: TextStyle(
            color: linkColor,
            decoration: TextDecoration.underline,
            decorationColor: linkColor,
          ),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          children: inlineSpans(
            m.group(7) ?? m.group(8)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }
    last = m.end;
  }
  if (last < source.length) spans.add(TextSpan(text: source.substring(last)));
  return spans;
}

class _BulletDot extends StatelessWidget {
  const _BulletDot({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : null,
        border: Border.all(color: color, width: 1.2),
      ),
    ),
  );
}
