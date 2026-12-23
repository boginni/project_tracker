import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/dto/entities/project_activity_entity.dart';
import 'project_kpis_component.dart';
import 'project_sessions_component.dart';

class ProjectActivitySuccessComponent extends StatelessWidget {
  const ProjectActivitySuccessComponent({
    super.key,
    required this.workspace,
    required this.showsAgentRuns,
    required this.sessionsInApp,
    required this.onShowUncommitted,
    required this.onShowLocalCommits,
    required this.onShowRemoteCommits,
    required this.onShowSecrets,
    required this.onToggleShowsAgentRuns,
    required this.onShowSession,
    required this.onResumeSession,
  });

  final ProjectActivityEntity workspace;
  final bool showsAgentRuns;
  final Set<String> sessionsInApp;
  final VoidCallback onShowUncommitted;
  final VoidCallback onShowLocalCommits;
  final VoidCallback onShowRemoteCommits;
  final VoidCallback onShowSecrets;
  final VoidCallback onToggleShowsAgentRuns;
  final ValueSetter<ProjectSessionEntity> onShowSession;
  final ValueSetter<ProjectSessionEntity> onResumeSession;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProjectKpisComponent(
          workspace: workspace,
          onShowUncommitted: onShowUncommitted,
          onShowLocalCommits: onShowLocalCommits,
          onShowRemoteCommits: onShowRemoteCommits,
          onShowSecrets: onShowSecrets,
        ),
        const SizedBox(height: 16),
        ProjectSessionsComponent(
          sessions: workspace.sessions,
          sessionsInApp: sessionsInApp,
          showsAgentRuns: showsAgentRuns,
          onToggleShowsAgentRuns: onToggleShowsAgentRuns,
          onShow: onShowSession,
          onResume: onResumeSession,
        ),
      ],
    );
  }
}
