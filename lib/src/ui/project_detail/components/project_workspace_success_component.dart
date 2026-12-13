import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/dto/entities/project_workspace_entity.dart';
import 'project_sessions_component.dart';
import 'working_tree_component.dart';

class ProjectWorkspaceSuccessComponent extends StatelessWidget {
  const ProjectWorkspaceSuccessComponent({
    super.key,
    required this.workspace,
    required this.expandedPaths,
    required this.collapsedFolders,
    required this.showsFolders,
    required this.showsAgentRuns,
    required this.sessionsInApp,
    required this.onTogglePath,
    required this.onToggleFolder,
    required this.onToggleShowsFolders,
    required this.onToggleShowsAgentRuns,
    required this.onShowSession,
    required this.onResumeSession,
  });

  final ProjectWorkspaceEntity workspace;
  final Set<String> expandedPaths;
  final Set<String> collapsedFolders;
  final bool showsFolders;
  final bool showsAgentRuns;
  final Set<String> sessionsInApp;
  final ValueSetter<String> onTogglePath;
  final ValueSetter<String> onToggleFolder;
  final VoidCallback onToggleShowsFolders;
  final VoidCallback onToggleShowsAgentRuns;
  final ValueSetter<ProjectSessionEntity> onShowSession;
  final ValueSetter<ProjectSessionEntity> onResumeSession;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProjectSessionsComponent(
          sessions: workspace.sessions,
          sessionsInApp: sessionsInApp,
          showsAgentRuns: showsAgentRuns,
          onToggleShowsAgentRuns: onToggleShowsAgentRuns,
          onShow: onShowSession,
          onResume: onResumeSession,
        ),
        const SizedBox(height: 16),
        WorkingTreeComponent(
          workingTree: workspace.workingTree,
          diffs: workspace.diffs,
          expandedPaths: expandedPaths,
          collapsedFolders: collapsedFolders,
          showsFolders: showsFolders,
          onToggle: onTogglePath,
          onToggleFolder: onToggleFolder,
          onToggleShowsFolders: onToggleShowsFolders,
        ),
      ],
    );
  }
}
