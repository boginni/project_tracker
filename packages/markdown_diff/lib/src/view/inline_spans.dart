import 'package:flutter/material.dart';

import 'markdown_diff_style.dart';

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
  var shownEnd = 0;

  for (final match in _inline.allMatches(source)) {
    if (match.start > shownEnd) {
      spans.add(TextSpan(text: source.substring(shownEnd, match.start)));
    }

    if (match.group(1) != null) {
      spans.add(
        TextSpan(
          text: match.group(1),
          style: markdownDiffMonoStyle.copyWith(
            backgroundColor: codeBackground,
          ),
        ),
      );
    } else if ((match.group(2) ?? match.group(3)) != null) {
      spans.add(
        TextSpan(
          children: inlineSpans(
            match.group(2) ?? match.group(3)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    } else if (match.group(4) != null) {
      spans.add(
        TextSpan(
          children: inlineSpans(
            match.group(4)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: const TextStyle(decoration: TextDecoration.lineThrough),
        ),
      );
    } else if (match.group(5) != null) {
      spans.add(
        TextSpan(
          text:
              '[image${match.group(5)!.isEmpty ? '' : ': ${match.group(5)}'}]',
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    } else if (match.group(6) != null) {
      spans.add(
        TextSpan(
          children: inlineSpans(
            match.group(6)!,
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
            match.group(7) ?? match.group(8)!,
            codeBackground,
            linkColor: linkColor,
          ),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }

    shownEnd = match.end;
  }

  if (shownEnd < source.length) {
    spans.add(TextSpan(text: source.substring(shownEnd)));
  }

  return spans;
}
