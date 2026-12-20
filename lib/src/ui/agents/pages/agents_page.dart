import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../components/agents_content_component.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../components/broadcast_agents_dialog.dart';
import '../components/outside_agents_dialog.dart';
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
            openProjects: controller.store.openProjects,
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
              title: context.l10n.chat_with_claude,
            ),
            onCloseProject: controller.closeProject,
          );
        },
      ),
    );
  }
}
