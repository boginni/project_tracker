import 'package:app_design_system/app_design_system.dart';
import '../controllers/open_in_target_enum.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/dto/entities/run_option_entity.dart';
import '../controllers/open_project_store.dart';
import '../controllers/project_git_action_enum.dart';
import 'open_project_agent_row_widget.dart';
import 'open_project_git_section_widget.dart';
import 'project_agents_menu_widget.dart';
import 'project_more_menu_widget.dart';
import 'project_run_menu_widget.dart';

/// Always the same size: two agents at most, the rest behind the menu.
class OpenProjectCard extends StatelessWidget {
  const OpenProjectCard({
    super.key,
    required this.card,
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
    required this.onClose,
  });

  static const width = 380.0;
  static const height = 320.0;
  static const shownAgentCount = 2;

  final OpenProjectStore card;
  final List<AgentEntity> agents;
  final bool isLookingForAgents;
  final String? Function(AgentEntity agent) dockIdOf;
  final ValueSetter<String> onOpenAgent;
  final VoidCallback onOpenMenu;
  final ValueSetter<ProjectSessionEntity> onResume;
  final VoidCallback onNewChat;
  final VoidCallback onOpenRun;
  final ValueSetter<RunOptionEntity> onRunOption;
  final ValueSetter<RunOptionEntity> onRerunOption;
  final ValueSetter<RunOptionEntity> onStopOption;
  final bool Function(RunOptionEntity option) isRunning;
  final VoidCallback onEditRunOptions;
  final VoidCallback onSetUp;
  final VoidCallback onStopSetup;
  final bool isSettingUp;
  final VoidCallback onEditSetupSteps;
  final VoidCallback onOpenDevices;
  final ValueSetter<String> onSelectDevice;
  final ValueSetter<OpenInTargetEnum> onOpenIn;
  final VoidCallback onInstall;
  final VoidCallback onOpenRemotes;
  final ValueSetter<ProjectGitActionEnum> onGitAction;
  final VoidCallback onSecrets;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final project = card.project;
    final icon = project.icon;
    final textTheme = Theme.of(context).textTheme;
    final hiddenCount = agents.length - shownAgentCount;

    return SizedBox(
      width: width,
      height: height,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: SizedBox.square(
                      dimension: 40,
                      child: icon == null
                          ? Icon(
                              project.isGroup
                                  ? Icons.workspaces_outlined
                                  : Icons.folder_outlined,
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image(
                                image: BytesImage(icon),
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall,
                          ),
                          Text(
                            project.isGroup
                                ? context.l10n.x_projects(
                                    project.memberPaths.length,
                                  )
                                : project.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: context.l10n.close_in_agents,
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              ValueListenableBuilder(
                valueListenable: card,
                builder: (context, gitState, child) {
                  return OpenProjectGitSectionWidget(
                    card: card,
                    state: gitState,
                    isGroup: project.isGroup,
                    onOpenRemotes: project.isGroup ? null : onOpenRemotes,
                    onGitAction: onGitAction,
                  );
                },
              ),
              ..._agentRows(context),
              if (hiddenCount > 0)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: card.menuController.open,
                    child: Text(context.l10n.x_more(hiddenCount)),
                  ),
                ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ProjectMoreMenuWidget(
                    card: card,
                    onOpenIn: onOpenIn,
                    onInstall: project.isGroup ? null : onInstall,
                    onOpenRemotes: project.isGroup ? null : onOpenRemotes,
                    onSecrets: onSecrets,
                  ),
                  if (project.isGroup == false) ...[
                    const SizedBox(width: 8),
                    ProjectRunMenuWidget(
                      card: card,
                      isRunning: isRunning,
                      onOpen: onOpenRun,
                      onRun: onRunOption,
                      onRerun: onRerunOption,
                      onStop: onStopOption,
                      onEditRunOptions: onEditRunOptions,
                      onSetUp: onSetUp,
                      onStopSetup: onStopSetup,
                      isSettingUp: isSettingUp,
                      onEditSetupSteps: onEditSetupSteps,
                      onOpenDevices: onOpenDevices,
                      onSelectDevice: onSelectDevice,
                    ),
                  ],
                  const SizedBox(width: 8),
                  ProjectAgentsMenuWidget(
                    card: card,
                    agents: agents,
                    dockIdOf: dockIdOf,
                    onOpenAgent: onOpenAgent,
                    onOpen: onOpenMenu,
                    onResume: onResume,
                    onNewChat: onNewChat,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _agentRows(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (agents.isEmpty) {
      return [
        SizedBox(
          height: OpenProjectAgentRowWidget.height,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              isLookingForAgents
                  ? context.l10n.looking_for_agents
                  : context.l10n.no_agent_running,
              style: textTheme.bodySmall,
            ),
          ),
        ),
      ];
    }

    return [
      for (final agent in agents.take(shownAgentCount))
        if (dockIdOf(agent) case final dockId)
          OpenProjectAgentRowWidget(
            agent: agent,
            onOpen: dockId == null ? null : () => onOpenAgent(dockId),
          ),
    ];
  }
}
