import 'package:flutter/material.dart';

import '../controllers/project_git_action_enum.dart';
import '../controllers/open_in_target_enum.dart';
import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../controllers/agents_store.dart';
import '../../../domain/dto/entities/run_option_entity.dart';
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
    required this.onOpenRun,
    required this.onRunOption,
    required this.onRerunOption,
    required this.onStopOption,
    required this.isRunning,
    required this.onEditRunOptions,
    required this.onSetUp,
    required this.onStopSetup,
    required this.isSettingUp,
    required this.onEditSetupSteps,
    required this.onOpenDevices,
    required this.onSelectDevice,
    required this.onOpenIn,
    required this.onInstall,
    required this.onOpenRemotes,
    required this.onGitAction,
    required this.onSecrets,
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
  final ValueSetter<OpenProjectStore> onOpenRun;
  final void Function(OpenProjectStore card, RunOptionEntity option)
  onRunOption;
  final void Function(OpenProjectStore card, RunOptionEntity option)
  onRerunOption;
  final void Function(OpenProjectStore card, RunOptionEntity option)
  onStopOption;
  final bool Function(OpenProjectStore card, RunOptionEntity option) isRunning;
  final ValueSetter<OpenProjectStore> onEditRunOptions;
  final ValueSetter<OpenProjectStore> onSetUp;
  final ValueSetter<OpenProjectStore> onStopSetup;
  final bool Function(OpenProjectStore card) isSettingUp;
  final ValueSetter<OpenProjectStore> onEditSetupSteps;
  final ValueSetter<OpenProjectStore> onOpenDevices;
  final void Function(OpenProjectStore card, String device) onSelectDevice;
  final void Function(OpenProjectStore card, OpenInTargetEnum target) onOpenIn;
  final ValueSetter<OpenProjectStore> onInstall;
  final ValueSetter<OpenProjectStore> onOpenRemotes;
  final void Function(OpenProjectStore card, ProjectGitActionEnum action)
  onGitAction;
  final ValueSetter<OpenProjectStore> onSecrets;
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
              onOpenRun: onOpenRun,
              onRunOption: onRunOption,
              onRerunOption: onRerunOption,
              onStopOption: onStopOption,
              isRunning: isRunning,
              onEditRunOptions: onEditRunOptions,
              onSetUp: onSetUp,
              onStopSetup: onStopSetup,
              isSettingUp: isSettingUp,
              onEditSetupSteps: onEditSetupSteps,
              onOpenDevices: onOpenDevices,
              onSelectDevice: onSelectDevice,
              onOpenIn: onOpenIn,
              onInstall: onInstall,
              onOpenRemotes: onOpenRemotes,
              onGitAction: onGitAction,
              onSecrets: onSecrets,
              onCloseProject: onCloseProject,
            ),
          ),
        ),
      ],
    );
  }
}
