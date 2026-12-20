import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/proposal_project_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import 'proposal_fix_widget.dart';

class ProposalFixesComponent extends StatelessWidget {
  const ProposalFixesComponent({
    super.key,
    required this.projects,
    required this.selection,
    required this.onToggle,
    required this.onModeChanged,
    required this.onStartAgents,
  });

  final List<ProposalProjectEntity> projects;
  final Map<String, FixModeEnum> selection;
  final ValueSetter<String> onToggle;
  final void Function(String name, FixModeEnum mode) onModeChanged;
  final VoidCallback onStartAgents;

  @override
  Widget build(BuildContext context) {
    final sorted = [...projects]
      ..sort((proposalProject, otherProject) {
        if (proposalProject.isInScope != otherProject.isInScope) {
          return proposalProject.isInScope ? -1 : 1;
        }

        return proposalProject.project.name.compareTo(
          otherProject.project.name,
        );
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.apply_the_fix_to_projects,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                FilledButton.icon(
                  onPressed: selection.isEmpty ? null : onStartAgents,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(context.l10n.start_x_agents(selection.length)),
                ),
              ],
            ),

            for (final proposalProject in sorted)
              ProposalFixWidget(
                entry: proposalProject,
                mode: selection[proposalProject.project.name],
                onToggle: () => onToggle(proposalProject.project.name),
                onModeChanged: (mode) =>
                    onModeChanged(proposalProject.project.name, mode),
              ),
          ],
        ),
      ),
    );
  }
}
