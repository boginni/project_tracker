import 'package:flutter/material.dart';
import '../diff/diff_stats_entity.dart';
import 'markdown_diff_store.dart';
import 'markdown_diff_labels_entity.dart';
import 'markdown_diff_style.dart';

class MarkdownDiffToolbarComponent extends StatelessWidget {
  const MarkdownDiffToolbarComponent({
    super.key,
    required this.store,
    required this.stats,
    this.labels = const MarkdownDiffLabelsEntity(),
    this.actions = const [],
  });

  final MarkdownDiffStore store;
  final DiffStatsEntity stats;
  final MarkdownDiffLabelsEntity labels;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
            selected: {store.isRendered},
            onSelectionChanged: (selected) =>
                store.isRendered = selected.single,
          ),
          FilterChip(
            label: Text(labels.changesOnly),
            selected: store.isChangesOnly,
            onSelected: (isChangesOnly) => store.isChangesOnly = isChangesOnly,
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
          ...actions,
        ],
      ),
    );
  }
}
