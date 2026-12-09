import 'package:flutter/material.dart';

import '../diff/diff_row.dart';
import '../diff/diff_row_type_enum.dart';
import '../diff/diff_stats.dart';
import '../diff/display_row.dart';
import '../diff/inline_change.dart';
import '../diff/myers_text_differ.dart';
import '../diff/text_differ.dart';
import 'markdown_diff_colors.dart';
import 'markdown_diff_controller.dart';
import 'markdown_diff_labels.dart';
import 'markdown_diff_style.dart';
import 'markdown_line.dart';

class MarkdownSplitDiffView extends StatelessWidget {
  const MarkdownSplitDiffView({
    super.key,
    required this.oldText,
    required this.newText,
    required this.controller,
    this.oldTitle,
    this.newTitle,
    this.labels = const MarkdownDiffLabels(),
    this.differ = const MyersTextDiffer(),
    this.toolbarActions = const [],
  });

  final String oldText;
  final String newText;
  final MarkdownDiffController controller;
  final String? oldTitle;
  final String? newTitle;
  final MarkdownDiffLabels labels;
  final TextDiffer differ;
  final List<Widget> toolbarActions;

  @override
  Widget build(BuildContext context) {
    final rows = differ.diff(oldText, newText);
    final stats = DiffStats.fromRows(rows);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final theme = Theme.of(context);
        final display = controller.isChangesOnly
            ? foldUnchanged(rows, expanded: controller.expandedFolds)
            : [for (final row in rows) LineRow(row)];
        final code = controller.isRendered ? CodeLines.of(rows) : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: [
                      ButtonSegment(
                        value: true,
                        icon: const Icon(Icons.visibility_outlined, size: 16),
                        label: Text(labels.rendered),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: const Icon(Icons.code, size: 16),
                        label: Text(labels.source),
                      ),
                    ],
                    selected: {controller.isRendered},
                    onSelectionChanged: (selected) =>
                        controller.isRendered = selected.single,
                  ),
                  FilterChip(
                    label: Text(labels.changesOnly),
                    selected: controller.isChangesOnly,
                    onSelected: (value) => controller.isChangesOnly = value,
                  ),
                  Text(
                    stats.isEmpty
                        ? labels.identical
                        : '+${stats.added}  −${stats.removed}  '
                              '~${stats.modified}',
                    style: markdownDiffMonoStyle.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ...toolbarActions,
                ],
              ),
            ),
            if (oldTitle != null || newTitle != null) ...[
              const Divider(height: 1),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _SideHeader(oldTitle ?? '')),
                    const VerticalDivider(width: 1),
                    Expanded(child: _SideHeader(newTitle ?? '')),
                  ],
                ),
              ),
            ],
            const Divider(height: 1),
            SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final displayRow in display)
                    switch (displayRow) {
                      LineRow(:final row) => _SplitRow(row, code: code),
                      FoldRow(:final hidden, :final id) => InkWell(
                        onTap: () => controller.expandFold(id),
                        child: Container(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          alignment: Alignment.center,
                          child: Text(
                            labels.unchangedLines(hidden.length),
                            style: markdownDiffMonoStyle.copyWith(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    },
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SideHeader extends StatelessWidget {
  const _SideHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        title,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow(this.row, {this.code});
  final DiffRow row;

  final CodeLines? code;

  @override
  Widget build(BuildContext context) {
    final colors = MarkdownDiffColors.of(context);
    final (leftBg, rightBg) = switch (row.type) {
      DiffRowTypeEnum.equal => (null, null),
      DiffRowTypeEnum.added => (null, colors.added),
      DiffRowTypeEnum.removed => (colors.removed, null),
      DiffRowTypeEnum.modified => (colors.removed, colors.added),
    };

    List<InlineSpan>? leftSpans;
    List<InlineSpan>? rightSpans;
    if (row.type == DiffRowTypeEnum.modified && code == null) {
      final parts = inlineChange(row.left!, row.right!);
      leftSpans = _emphasise(parts.left, colors.removedText);
      rightSpans = _emphasise(parts.right, colors.addedText);
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Cell(
              row.leftNumber,
              row.left,
              leftBg,
              spans: leftSpans,
              rendered: code != null,
              inCode: code?.left.contains(row.leftNumber) ?? false,
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _Cell(
              row.rightNumber,
              row.right,
              rightBg,
              spans: rightSpans,
              rendered: code != null,
              inCode: code?.right.contains(row.rightNumber) ?? false,
            ),
          ),
        ],
      ),
    );
  }

  static List<InlineSpan> _emphasise(List<String> parts, Color color) => [
    TextSpan(text: parts[0]),
    TextSpan(
      text: parts[1],
      style: TextStyle(
        backgroundColor: color.withValues(alpha: 0.25),
        fontWeight: FontWeight.w700,
      ),
    ),
    TextSpan(text: parts[2]),
  ];
}

class _Cell extends StatelessWidget {
  const _Cell(
    this.number,
    this.text,
    this.background, {
    this.spans,
    this.rendered = false,
    this.inCode = false,
  });

  final int? number;
  final String? text;
  final Color? background;
  final List<InlineSpan>? spans;
  final bool rendered;
  final bool inCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: text == null
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25)
          : background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            padding: const EdgeInsets.only(right: 8),
            alignment: Alignment.topRight,
            child: Text(
              number?.toString() ?? '',
              style: markdownDiffMonoStyle.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.7,
                ),
              ),
            ),
          ),
          Expanded(
            child: text == null
                ? const SizedBox.shrink()
                : rendered
                ? MarkdownLine(text!, inCode: inCode)
                : Text.rich(
                    TextSpan(children: spans ?? [TextSpan(text: text)]),
                    style: markdownDiffMonoStyle,
                  ),
          ),
        ],
      ),
    );
  }
}
