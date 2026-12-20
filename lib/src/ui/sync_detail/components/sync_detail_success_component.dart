import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import 'sync_detail_agents_component.dart';
import 'sync_project_card.dart';
import 'sync_summary_component.dart';

class SyncDetailSuccessComponent extends StatelessWidget {
  const SyncDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.expandedProjects,
    required this.refactorSelection,
    required this.onToggleExpanded,
    required this.onToggleRefactor,
    required this.onToggleAllRefactors,
    required this.onStartRefactors,
    required this.onOpenProject,
    required this.onOpenVersion,
    required this.expandedAgents,
    required this.isProcedureExpanded,
    required this.onToggleAgent,
    required this.onToggleProcedure,
    required this.onOpenFile,
    required this.claudeMdDiffControllers,
    required this.onApplyClaudeMd,
    required this.onDiscardClaudeMd,
  });

  final SyncDetailEntity detail;
  final Set<String> expandedProjects;
  final Set<String> refactorSelection;
  final ValueSetter<String> onToggleExpanded;
  final ValueSetter<String> onToggleRefactor;
  final VoidCallback onToggleAllRefactors;
  final VoidCallback onStartRefactors;
  final ValueSetter<String> onOpenProject;
  final ValueSetter<String> onOpenVersion;
  final Set<String> expandedAgents;
  final bool isProcedureExpanded;
  final ValueSetter<String> onToggleAgent;
  final VoidCallback onToggleProcedure;
  final ValueSetter<String> onOpenFile;
  final Map<String, MarkdownDiffStore> claudeMdDiffControllers;
  final ValueSetter<String> onApplyClaudeMd;
  final ValueSetter<String> onDiscardClaudeMd;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SyncSummaryComponent(
          detail: detail,
          refactorSelection: refactorSelection,
          onToggleAllRefactors: onToggleAllRefactors,
          onStartRefactors: onStartRefactors,
          onOpenVersion: onOpenVersion,
        ),
        const SizedBox(height: 16),

        for (final syncProject in detail.projects)
          SyncProjectCard(
            entry: syncProject,
            isExpanded: expandedProjects.contains(syncProject.project.name),
            isSelectedForRefactor: refactorSelection.contains(
              syncProject.project.name,
            ),
            onToggleExpanded: () => onToggleExpanded(syncProject.project.name),
            onToggleRefactor: () => onToggleRefactor(syncProject.project.name),
            onOpenProject: () => onOpenProject(syncProject.project.name),
            claudeMdDiffController:
                claudeMdDiffControllers[syncProject.project.name],
            onApplyClaudeMd: () => onApplyClaudeMd(syncProject.project.name),
            onDiscardClaudeMd: () =>
                onDiscardClaudeMd(syncProject.project.name),
          ),

        const SizedBox(height: 24),
        SyncDetailAgentsComponent(
          detail: detail,
          expandedAgents: expandedAgents,
          isProcedureExpanded: isProcedureExpanded,
          onToggleAgent: onToggleAgent,
          onToggleProcedure: onToggleProcedure,
          onOpenFile: onOpenFile,
        ),
      ],
    );
  }
}
