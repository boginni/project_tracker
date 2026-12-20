import 'package:flutter/material.dart';

class LabeledLinesWidget extends StatelessWidget {
  const LabeledLinesWidget({
    super.key,
    required this.label,
    required this.lines,
    this.onTapLine,
  });

  final String label;
  final List<String> lines;

  /// Makes each line a link.
  final ValueSetter<String>? onTapLine;

  @override
  Widget build(BuildContext context) {
    const monospace = TextStyle(fontFamily: 'monospace', fontSize: 12.5);
    final theme = Theme.of(context);
    final onTapLine = this.onTapLine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(label, style: theme.textTheme.labelLarge),

        for (final line in lines)
          if (onTapLine == null)
            SelectableText(line, style: monospace)
          else
            InkWell(
              onTap: () => onTapLine(line),
              child: Text(
                line,
                style: monospace.copyWith(color: theme.colorScheme.primary),
              ),
            ),
      ],
    );
  }
}
