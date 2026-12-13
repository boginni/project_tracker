import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ProposalToolbarComponent extends StatelessWidget {
  const ProposalToolbarComponent({
    super.key,
    required this.isEditing,
    required this.isSaving,
    required this.hasUnsavedChanges,
    required this.onToggleEditing,
    required this.onSave,
    required this.onDiscard,
  });

  final bool isEditing;
  final bool isSaving;
  final bool hasUnsavedChanges;
  final VoidCallback onToggleEditing;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.visibility_outlined),
              label: Text(context.l10n.preview),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.edit_outlined),
              label: Text(context.l10n.edit),
            ),
          ],
          selected: {isEditing},
          onSelectionChanged: (_) => onToggleEditing(),
        ),
        if (hasUnsavedChanges)
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                context.l10n.unsaved_changes,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.tertiary,
                ),
              ),
              TextButton(
                onPressed: isSaving ? null : onDiscard,
                child: Text(context.l10n.discard),
              ),
              FilledButton.icon(
                onPressed: isSaving ? null : onSave,
                icon: const Icon(Icons.save_outlined),
                label: Text(context.l10n.save),
              ),
            ],
          ),
      ],
    );
  }
}
