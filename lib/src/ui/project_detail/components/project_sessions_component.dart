import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_session_entity.dart';
import 'project_session_tile.dart';

class ProjectSessionsComponent extends StatelessWidget {
  const ProjectSessionsComponent({
    super.key,
    required this.sessions,
    required this.sessionsInApp,
    required this.showsAgentRuns,
    required this.onToggleShowsAgentRuns,
    required this.onShow,
    required this.onResume,
  });

  final List<ProjectSessionEntity> sessions;
  final Set<String> sessionsInApp;
  final bool showsAgentRuns;
  final VoidCallback onToggleShowsAgentRuns;
  final ValueSetter<ProjectSessionEntity> onShow;
  final ValueSetter<ProjectSessionEntity> onResume;

  @override
  Widget build(BuildContext context) {
    final sorted = [
      ...sessions.where((session) => session.isLive),
      ...sessions.where((session) => !session.isLive),
    ];
    final conversations = sorted.where((session) => !session.isAgentRun);
    final agentRuns = sorted.where((session) => session.isAgentRun);
    final running = agentRuns.where((session) => session.isLive).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              context.l10n.claude_sessions,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (conversations.isEmpty) Text(context.l10n.no_sessions_yet),

            for (final session in conversations)
              ProjectSessionTile(
                key: ValueKey(session.sessionId),
                session: session,
                isInApp: sessionsInApp.contains(session.sessionId),
                onShow: () => onShow(session),
                onResume: () => onResume(session),
              ),

            if (agentRuns.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.precision_manufacturing_outlined),
                title: Text(context.l10n.agent_runs_x(agentRuns.length)),
                subtitle: running == 0
                    ? null
                    : Text(context.l10n.x_open_now(running)),
                trailing: Icon(
                  showsAgentRuns ? Icons.expand_less : Icons.expand_more,
                ),
                onTap: onToggleShowsAgentRuns,
              ),
            if (showsAgentRuns)
              for (final session in agentRuns)
                ProjectSessionTile(
                  key: ValueKey(session.sessionId),
                  session: session,
                  isInApp: sessionsInApp.contains(session.sessionId),
                  onShow: () => onShow(session),
                  onResume: () => onResume(session),
                ),
          ],
        ),
      ),
    );
  }
}
