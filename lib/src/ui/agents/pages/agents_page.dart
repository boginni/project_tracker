import 'dart:async';

import '../../secrets/components/secrets_dialog.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../git_remotes/components/git_remotes_dialog.dart';
import '../../../domain/dto/entities/agent_entity.dart';
import '../components/agents_content_component.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../components/broadcast_agents_dialog.dart';
import '../components/outside_agents_dialog.dart';
import '../components/run_options_dialog.dart';
import '../components/setup_steps_dialog.dart';
import '../controllers/open_project_store.dart';
import '../controllers/project_git_action_enum.dart';
import '../../git/app_git_dialogs_extension.dart';
import '../controllers/agents_controller.dart';

class AgentsPage extends StatefulWidget {
  const AgentsPage({
    super.key,
    required this.controller,
  });

  final AgentsController controller;

  @override
  State<AgentsPage> createState() => _AgentsPageState();
}

class _AgentsPageState extends State<AgentsPage> {
  AgentsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> showOutsideAgents(List<AgentEntity> agents) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return OutsideAgentsDialog(agents: agents);
      },
    );
  }

  Future<void> showBroadcastChats(List<AgentChatStore> chats) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return BroadcastAgentsDialog(
          chats: chats,
          onOpen: controller.openInPanel,
        );
      },
    );
  }

  Future<void> showRunOptions(OpenProjectStore card) {
    final editor = controller.runOptionsEditorOf(card);

    editor.open();

    return showDialog<void>(
      context: context,
      builder: (context) {
        return RunOptionsDialog(
          card: card,
          onSelect: editor.select,
          onAdd: (kind, defaultName) =>
              editor.add(kind, defaultName: defaultName),
          onDelete: editor.deleteSelected,
          onDuplicate: (index, copyName) =>
              editor.duplicate(index, copyName: copyName),
          onReorder: (isGroup, oldIndex, newIndex) => editor.reorder(
            isGroup: isGroup,
            oldIndex: oldIndex,
            newIndex: newIndex,
          ),
          onSave: editor.save,
          onPickEntryPoint: editor.pickEntryPoint,
          onPickEnvFile: editor.pickEnvFile,
          onPickWorkingDirectory: editor.pickWorkingDirectory,
          onToggleMember: editor.toggleMember,
        );
      },
    );
  }

  /// Asks for the steps when the project has none yet.
  Future<void> onSetUp(OpenProjectStore card) async {
    final hasSteps = await controller.setupController.setUp(
      card,
      title: context.l10n.setup,
    );

    if (hasSteps == false && mounted) {
      await showSetupSteps(card);
    }
  }

  Future<void> showSetupSteps(OpenProjectStore card) {
    final editor = controller.setupController.editorOf(card);

    unawaited(editor.open());

    return showDialog<void>(
      context: context,
      builder: (context) {
        return SetupStepsDialog(
          card: card,
          onAdd: editor.add,
          onRemove: editor.remove,
          onReorder: editor.reorder,
          onUseDefaults: editor.useDefaults,
          onSave: editor.save,
        );
      },
    );
  }

  Future<void> onGitAction(
    OpenProjectStore card,
    ProjectGitActionEnum action,
  ) async {
    final git = controller.gitController;

    switch (action) {
      case ProjectGitActionEnum.fetch:
        final failed = await git.fetch(card);

        if (failed.isNotEmpty && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                [
                  for (final action in failed)
                    context.l10n.could_not_fetch_x_y(
                      action.repository.name,
                      action.output,
                    ),
                ].join('\n'),
              ),
            ),
          );
        }
      case ProjectGitActionEnum.reviewAndCommit:
        unawaited(git.startCommitReview(card));
        await context.showAppCommitReview(git.commitReviewController);
      case ProjectGitActionEnum.commitAll:
        git.startQuickCommit(card);
        await context.showAppQuickCommit(git.quickCommitController);
      case ProjectGitActionEnum.agentCommits:
        await git.commitWithAgent(card, title: context.l10n.commit);
      case ProjectGitActionEnum.push:
        unawaited(git.startPushReview(card));
        await context.showAppPushReview(git.pushReviewController);
    }

    await controller.refreshGitOf(card);
  }

  Future<void> onSecrets(OpenProjectStore card) async {
    unawaited(controller.openSecrets(card));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return SecretsDialog(controller: controller.secretsController);
      },
    );
    await controller.refreshGitOf(card);
  }

  Future<void> showGitRemotes(OpenProjectStore card) async {
    final gitRemotes = controller.gitRemotesController;

    unawaited(
      gitRemotes.open(name: card.project.name, path: card.project.path),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return GitRemotesDialog(
          store: gitRemotes.store,
          onEdit: gitRemotes.startEditing,
          onRemove: gitRemotes.remove,
          onSubmit: gitRemotes.submit,
          onCancelEditing: gitRemotes.cancelEditing,
        );
      },
    );
    await controller.refreshGitOf(card);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.agents)),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          controller.store,
          controller.terminalController.store,
        ]),
        builder: (context, child) {
          return AgentsContentComponent(
            state: controller.store.state,
            openProjects: controller.store.openCards,
            broadcastChats: controller.broadcastChats,
            dockIdOf: controller.dockIdOf,
            onShowOutsideAgents: showOutsideAgents,
            onShowBroadcastChats: showBroadcastChats,
            onRetry: controller.retry,
            onOpenAgent: controller.openInPanel,
            onOpenMenu: controller.loadConversations,
            onResume: controller.resume,
            onNewChat: (project) => controller.openChat(
              project,
              title: context.l10n.chat_with_the_agent,
            ),
            onOpenRun: controller.loadRunOptions,
            onRunOption: controller.runOption,
            onRerunOption: controller.rerunOption,
            onStopOption: controller.stopOption,
            isRunning: (card, option) =>
                controller.runningSessionIdsOf(card, option).isNotEmpty,
            onEditRunOptions: showRunOptions,
            onSetUp: onSetUp,
            onStopSetup: (card) => controller.setupController.stop(
              card,
              title: context.l10n.setup,
            ),
            isSettingUp: (card) =>
                controller.setupController.runningSessionIdOf(
                  card,
                  title: context.l10n.setup,
                ) !=
                null,
            onEditSetupSteps: showSetupSteps,
            onOpenDevices: controller.loadDevicesOf,
            onSelectDevice: controller.setRunDeviceOf,
            onOpenIn: controller.openIn,
            onInstall: (card) => controller.install(
              card,
              title: context.l10n.install_x(card.project.name),
            ),
            onOpenRemotes: showGitRemotes,
            onGitAction: onGitAction,
            onSecrets: onSecrets,
            onCloseProject: controller.closeProject,
          );
        },
      ),
    );
  }
}
