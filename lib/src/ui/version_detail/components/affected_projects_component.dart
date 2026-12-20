import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/affected_project_entity.dart';
import '../../../domain/dto/entities/tracked_project_entity.dart';

class AffectedProjectsComponent extends StatelessWidget {
  const AffectedProjectsComponent({
    super.key,
    required this.projects,
    required this.behindCount,
    required this.onApplyToBehind,
    required this.onAskRefactor,
  });

  final List<AffectedProjectEntity> projects;
  final int behindCount;
  final VoidCallback onApplyToBehind;
  final ValueSetter<TrackedProjectEntity> onAskRefactor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.affected_projects,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (behindCount > 0)
              FilledButton.icon(
                onPressed: onApplyToBehind,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  context.l10n.apply_to_x_projects_behind(behindCount),
                ),
              ),
          ],
        ),

        for (final affected in projects)
          Card(
            child: ListTile(
              title: Text(affected.project.name),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: StatusChipWidget(
                  label: switch (affected) {
                    _ when affected.isDirectChange =>
                      context.l10n.changed_directly,
                    _ when affected.hasThisVersion => context.l10n.up_to_date,
                    _ => context.l10n.behind,
                  },
                  tone: affected.isDirectChange || affected.hasThisVersion
                      ? StatusToneEnum.positive
                      : StatusToneEnum.warning,
                ),
              ),
              trailing: TextButton.icon(
                onPressed: () => onAskRefactor(affected.project),
                icon: const Icon(Icons.construction),
                label: Text(context.l10n.ask_claude_to_refactor),
              ),
            ),
          ),
      ],
    );
  }
}
