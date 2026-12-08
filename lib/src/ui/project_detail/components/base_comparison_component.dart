import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/base_comparison_entity.dart';
import '../../../domain/dto/entities/harness_preview_entity.dart';
import '../../../domain/dto/enums/preview_status_enum.dart';
import 'file_change_tile.dart';

class BaseComparisonComponent extends StatelessWidget {
  const BaseComparisonComponent({
    super.key,
    required this.comparison,
    required this.preview,
    required this.expandedPaths,
    required this.onToggle,
    required this.onRequestPreview,
    required this.onApplyPreview,
    required this.onDiscardPreview,
  });

  final BaseComparisonEntity comparison;
  final HarnessPreviewEntity? preview;
  final Set<String> expandedPaths;
  final ValueSetter<String> onToggle;
  final VoidCallback onRequestPreview;
  final VoidCallback onApplyPreview;
  final VoidCallback onDiscardPreview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final preview = this.preview;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    context.l10n.compared_with_x(comparison.baseName),
                    style: textTheme.titleMedium,
                  ),
                ),
                if (preview == null)
                  FilledButton.tonalIcon(
                    onPressed: onRequestPreview,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(context.l10n.preview_update),
                  ),
              ],
            ),
            Text(
              comparison.isSameAsBase
                  ? context.l10n.same_harness_as_the_base
                  : context.l10n.x_files_differ_from_the_base_message(
                      comparison.differences.length,
                    ),
              style: textTheme.bodySmall,
            ),
            for (final diff in comparison.differences)
              FileChangeTile(
                diff: diff,
                isExpanded: expandedPaths.contains('base/${diff.path}'),
                onToggle: () => onToggle('base/${diff.path}'),
              ),
            if (preview != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text(
                              switch (preview.status) {
                                PreviewStatusEnum.requested =>
                                  context.l10n.claude_is_preparing_the_preview,
                                PreviewStatusEnum.done =>
                                  context.l10n.preview_ready,
                                PreviewStatusEnum.failed =>
                                  context.l10n.preview_failed,
                              },
                              style: textTheme.titleSmall,
                            ),
                          ),
                          TextButton(
                            onPressed: onDiscardPreview,
                            child: Text(context.l10n.discard),
                          ),
                          if (preview.status == PreviewStatusEnum.done)
                            FilledButton(
                              onPressed: onApplyPreview,
                              child: Text(context.l10n.apply),
                            ),
                        ],
                      ),
                      if (preview.summary.isNotEmpty)
                        SelectableText(preview.summary),
                      if (preview.status == PreviewStatusEnum.done &&
                          preview.changes.isEmpty)
                        Text(context.l10n.nothing_would_change),
                      for (final diff in preview.changes)
                        FileChangeTile(
                          diff: diff,
                          isExpanded: expandedPaths.contains(
                            'preview/${diff.path}',
                          ),
                          onToggle: () => onToggle('preview/${diff.path}'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
