import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../controllers/agents_store.dart';
import '../controllers/open_project_store.dart';
import 'open_projects_component.dart';
import 'other_agents_component.dart';
import 'usage_summary_component.dart';

/// The cards show at once; only the agents in them wait for the live sessions.
class AgentsContentComponent extends StatelessWidget {
  const AgentsContentComponent({
    super.key,
    required this.state,
    required this.openProjects,
    required this.broadcastChats,
    required this.dockIdOf,
    required this.onShowOutsideAgents,
    required this.onShowBroadcastChats,
    required this.onRetry,
    required this.onOpenAgent,
    required this.onOpenMenu,
    required this.onResume,
    required this.onNewChat,
    required this.onCloseProject,
  });

  final AgentsStoreState state;
  final List<OpenProjectStore> openProjects;

  /// The chats broadcasts started that are still open.
  final List<AgentChatStore> broadcastChats;
  final String? Function(AgentEntity agent) dockIdOf;
  final ValueSetter<List<AgentEntity>> onShowOutsideAgents;
  final ValueSetter<List<AgentChatStore>> onShowBroadcastChats;
  final VoidCallback onRetry;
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
    final state = this.state;
    final agents = state is AgentsStoreSuccessState
        ? state.overview.agents
        : const <AgentEntity>[];
    final outsideAgents = [
      for (final agent in agents)
        if (dockIdOf(agent) == null) agent,
    ];

    return CustomScrollView(
      slivers: [
        if (state case AgentsStoreSuccessState(:final overview))
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: UsageSummaryComponent(
                summary: overview.summary,
                agents: overview.agents,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          sliver: SliverToBoxAdapter(
            child: OtherAgentsComponent(
              state: state,
              outsideCount: outsideAgents.length,
              broadcastCount: broadcastChats.length,
              onShowOutside: () => onShowOutsideAgents(outsideAgents),
              onShowBroadcasts: () => onShowBroadcastChats(broadcastChats),
              onRetry: onRetry,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          sliver: SliverToBoxAdapter(
            child: OpenProjectsComponent(
              openProjects: openProjects,
              agents: agents,
              isLookingForAgents: state is! AgentsStoreSuccessState,
              dockIdOf: dockIdOf,
              onOpenAgent: onOpenAgent,
              onOpenMenu: onOpenMenu,
              onResume: onResume,
              onNewChat: onNewChat,
              onCloseProject: onCloseProject,
            ),
          ),
        ),
      ],
    );
  }
}
