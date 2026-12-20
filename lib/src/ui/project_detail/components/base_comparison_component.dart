import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/base_comparison_entity.dart';
import '../../../domain/dto/entities/harness_preview_entity.dart';
import 'file_change_tile.dart';
import 'harness_preview_component.dart';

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
              HarnessPreviewComponent(
                preview: preview,
                expandedPaths: expandedPaths,
                onToggle: onToggle,
                onApply: onApplyPreview,
                onDiscard: onDiscardPreview,
              ),
          ],
        ),
      ),
    );
  }
}
