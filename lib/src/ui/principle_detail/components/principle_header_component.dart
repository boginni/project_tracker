import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';

class PrincipleHeaderComponent extends StatelessWidget {
  const PrincipleHeaderComponent({
    super.key,
    required this.principle,
    required this.groupTitle,
    required this.isSaving,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
    required this.onImproveWriting,
  });

  final HarnessPrincipleEntity principle;
  final String? groupTitle;
  final bool isSaving;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final VoidCallback onImproveWriting;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isActive = principle.status == PrincipleStatusEnum.active;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(principle.title, style: textTheme.headlineSmall),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(principle.id, style: textTheme.labelMedium),
            if (groupTitle case final groupTitle?)
              StatusChipWidget(
                label: groupTitle,
                tone: StatusToneEnum.neutral,
                icon: Icons.folder_outlined,
              ),
            if (isActive)
              StatusChipWidget(
                label: context.l10n.active,
                tone: StatusToneEnum.positive,
                icon: Icons.lightbulb,
              )
            else
              StatusChipWidget(
                label: context.l10n.under_analysis,
                tone: StatusToneEnum.warning,
                icon: Icons.science_outlined,
              ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: Text(context.l10n.edit),
            ),
            OutlinedButton.icon(
              onPressed: onImproveWriting,
              icon: const Icon(Icons.auto_fix_high),
              label: Text(context.l10n.improve_writing),
            ),
            OutlinedButton.icon(
              onPressed: isSaving ? null : onToggleStatus,
              icon: Icon(
                isActive ? Icons.science_outlined : Icons.lightbulb_outline,
              ),
              label: Text(
                isActive
                    ? context.l10n.move_to_under_analysis
                    : context.l10n.mark_as_active,
              ),
            ),
            TextButton.icon(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              label: Text(context.l10n.delete),
            ),
          ],
        ),
      ],
    );
  }
}
