import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/dto/entities/tracked_project_entity.dart';
import 'project_chips_widget.dart';
import 'setup_node_card.dart';

class HarnessSuccessComponent extends StatelessWidget {
  const HarnessSuccessComponent({
    super.key,
    required this.tree,
    required this.onOpenFile,
    required this.onOpenInAndroidStudio,
    required this.onAskClaudeInSetup,
    required this.onAskClaudeWithGroup,
    required this.onTapProject,
  });

  final HarnessTreeEntity tree;
  final ValueSetter<String> onOpenFile;
  final ValueSetter<String> onOpenInAndroidStudio;
  final ValueSetter<SetupNodeEntity> onAskClaudeInSetup;
  final ValueSetter<GroupNodeEntity> onAskClaudeWithGroup;
  final ValueSetter<TrackedProjectEntity> onTapProject;

  @override
  Widget build(BuildContext context) {
    if (tree.setups.isEmpty && tree.unassignedProjects.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(
                context.l10n.no_setups_yet,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                context.l10n.add_template_project_as_setup,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final node in tree.setups)
          SetupNodeCard(
            node: node,
            onOpenFile: onOpenFile,
            onOpenInAndroidStudio: () =>
                onOpenInAndroidStudio(node.setup.templateDirectory),
            onAskClaude: () => onAskClaudeInSetup(node),
            onAskClaudeWithGroup: onAskClaudeWithGroup,
            onTapProject: onTapProject,
          ),

        if (tree.unassignedProjects.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.projects_without_setup,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ProjectChipsWidget(
            projects: tree.unassignedProjects,
            onTap: onTapProject,
          ),
        ],
      ],
    );
  }
}
