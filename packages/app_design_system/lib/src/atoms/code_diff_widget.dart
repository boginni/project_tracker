import 'package:flutter/material.dart';

import 'code_diff_line_type_enum.dart';

class CodeDiffLine {
  const CodeDiffLine({
    required this.type,
    required this.text,
  });

  final CodeDiffLineTypeEnum type;
  final String text;
}

class CodeDiffWidget extends StatelessWidget {
  const CodeDiffWidget({
    super.key,
    required this.lines,
  });

  final List<CodeDiffLine> lines;

  static const _added = Color(0x3328A745);
  static const _removed = Color(0x33D73A49);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      height: 1.4,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines)
              ColoredBox(
                color: switch (line.type) {
                  CodeDiffLineTypeEnum.added => _added,
                  CodeDiffLineTypeEnum.removed => _removed,
                  CodeDiffLineTypeEnum.hunk =>
                    theme.colorScheme.surfaceContainerHigh,
                  CodeDiffLineTypeEnum.context => Colors.transparent,
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    switch (line.type) {
                      CodeDiffLineTypeEnum.added => '+ ${line.text}',
                      CodeDiffLineTypeEnum.removed => '- ${line.text}',
                      CodeDiffLineTypeEnum.context => '  ${line.text}',
                      CodeDiffLineTypeEnum.hunk => line.text,
                    },
                    style: line.type == CodeDiffLineTypeEnum.hunk
                        ? style?.copyWith(color: theme.colorScheme.outline)
                        : style,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
