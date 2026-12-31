import 'package:app_l10n/app_l10n.dart';
import '../controllers/project_git_action_enum.dart';
import '../controllers/open_in_target_enum.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/dto/entities/run_option_entity.dart';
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
                  onOpenRun: () => onOpenRun(card),
                  onRunOption: (option) => onRunOption(card, option),
                  onRerunOption: (option) => onRerunOption(card, option),
                  onStopOption: (option) => onStopOption(card, option),
                  isRunning: (option) => isRunning(card, option),
                  onEditRunOptions: () => onEditRunOptions(card),
                  onSetUp: () => onSetUp(card),
                  onStopSetup: () => onStopSetup(card),
                  isSettingUp: isSettingUp(card),
                  onEditSetupSteps: () => onEditSetupSteps(card),
                  onOpenDevices: () => onOpenDevices(card),
                  onSelectDevice: (device) => onSelectDevice(card, device),
                  onOpenIn: (target) => onOpenIn(card, target),
                  onInstall: () => onInstall(card),
                  onOpenRemotes: () => onOpenRemotes(card),
                  onGitAction: (action) => onGitAction(card, action),
                  onSecrets: () => onSecrets(card),
                  onClose: () => onCloseProject(card.project),
                ),
            ],
          ),
      ],
    );
  }
}
