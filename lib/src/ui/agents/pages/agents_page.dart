import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../git_remotes/components/git_remotes_dialog.dart';
import '../../../domain/dto/entities/agent_entity.dart';
import '../components/agents_content_component.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../components/broadcast_agents_dialog.dart';
import '../components/outside_agents_dialog.dart';
import '../components/run_options_dialog.dart';
import '../controllers/open_project_store.dart';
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
            onOpenIn: controller.openIn,
            onInstall: (card) => controller.install(
              card,
              title: context.l10n.install_x(card.project.name),
            ),
            onOpenRemotes: showGitRemotes,
            onCloseProject: controller.closeProject,
          );
        },
      ),
    );
  }
}
