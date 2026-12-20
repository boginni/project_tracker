import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../controllers/open_project_store.dart';
import 'agents_section_title_widget.dart';
import 'open_project_card.dart';

class OpenProjectsComponent extends StatelessWidget {
  const OpenProjectsComponent({
    super.key,
    required this.openProjects,
    required this.agents,
    required this.isLookingForAgents,
    required this.dockIdOf,
    required this.onOpenAgent,
    required this.onOpenMenu,
    required this.onResume,
    required this.onNewChat,
    required this.onCloseProject,
  });

  final List<OpenProjectStore> openProjects;
  final List<AgentEntity> agents;
  final bool isLookingForAgents;
  final String? Function(AgentEntity agent) dockIdOf;
  final ValueSetter<String> onOpenAgent;
  final ValueSetter<OpenProjectStore> onOpenMenu;
  final void Function(
    ProjectIdentityEntity project,
    ProjectSessionEntity conversation,
  )
  onResume;
  final ValueSetter<ProjectIdentityEntity> onNewChat;
  final ValueSetter<ProjectIdentityEntity> onCloseProject;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AgentsSectionTitleWidget(title: context.l10n.open_projects),
        if (openProjects.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(context.l10n.open_a_project_to_keep_it_here),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final card in openProjects)
                OpenProjectCard(
                  key: ValueKey(card.project.path),
                  card: card,
                  agents: [
                    for (final agent in agents)
                      if (card.project.contains(agent.session.workingDirectory))
                        agent,
                  ],
                  isLookingForAgents: isLookingForAgents,
                  dockIdOf: dockIdOf,
                  onOpenAgent: onOpenAgent,
                  onOpenMenu: () => onOpenMenu(card),
                  onResume: (conversation) =>
                      onResume(card.project, conversation),
                  onNewChat: () => onNewChat(card.project),
                  onClose: () => onCloseProject(card.project),
                ),
            ],
          ),
      ],
    );
  }
}
