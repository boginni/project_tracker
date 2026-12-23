import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/harness_preview_entity.dart';
import '../../../domain/dto/enums/preview_status_enum.dart';
import 'file_change_tile.dart';

class HarnessPreviewComponent extends StatelessWidget {
  const HarnessPreviewComponent({
    super.key,
    required this.preview,
    required this.expandedPaths,
    required this.onToggle,
    required this.onApply,
    required this.onDiscard,
  });

  final HarnessPreviewEntity preview;
  final Set<String> expandedPaths;
  final ValueSetter<String> onToggle;
  final VoidCallback onApply;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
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
                        context.l10n.the_agent_is_preparing_the_preview,
                      PreviewStatusEnum.done => context.l10n.preview_ready,
                      PreviewStatusEnum.failed => context.l10n.preview_failed,
                    },
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: onDiscard,
                  child: Text(context.l10n.discard),
                ),
                if (preview.status == PreviewStatusEnum.done)
                  FilledButton(
                    onPressed: onApply,
                    child: Text(context.l10n.apply),
                  ),
              ],
            ),
            if (preview.summary.isNotEmpty) SelectableText(preview.summary),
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
    );
  }
}
