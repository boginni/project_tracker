import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/material.dart';

import '../../agent_chat/components/agent_chat_card_widget.dart';
import '../../agent_chat/components/agent_chat_component.dart';
import '../../agent_chat/controllers/agent_chat_controller.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../../broadcast/controllers/broadcast_controller.dart';
import '../../broadcast/pages/broadcast_page.dart';
import '../controllers/terminal_controller.dart';
import '../components/terminal_dock_labels_builder.dart';

class TerminalDockPage extends StatelessWidget {
  const TerminalDockPage({
    super.key,
    required this.controller,
    required this.broadcastController,
  });

  final TerminalController controller;
  final BroadcastController broadcastController;

  Future<void> onNewTerminal(BuildContext context) {
    return controller.openSession(title: context.l10n.shell);
  }

  Future<void> onAskClaude(BuildContext context) {
    return controller.openClaude(title: context.l10n.claude);
  }

  Future<void> onNewChat(BuildContext context) {
    return controller.openChat(title: context.l10n.chat_with_claude);
  }

  void onSendAndGoBack(AgentChatController chatController) {
    if (chatController.send()) {
      controller.showAgents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TerminalDockOverlayView<AgentChatStore>(
      controller: controller,
      labels: terminalDockLabels(context),
      onCloseTab: controller.closeChat,
      actions: [
        IconButton(
          tooltip: context.l10n.send_one_message_to_several_projects,
          onPressed: broadcastController.open,
          icon: const Icon(Icons.campaign_outlined),
        ),
        IconButton(
          tooltip: context.l10n.ask_claude,
          onPressed: () => onAskClaude(context),
          icon: const Icon(Icons.auto_awesome),
        ),
        IconButton(
          tooltip: context.l10n.new_chat,
          onPressed: () => onNewChat(context),
          icon: const Icon(Icons.forum_outlined),
        ),
        IconButton(
          tooltip: context.l10n.new_terminal,
          onPressed: () => onNewTerminal(context),
          icon: const Icon(Icons.add),
        ),
      ],
      emptyActions: [
        FilledButton.icon(
          onPressed: () => onAskClaude(context),
          icon: const Icon(Icons.auto_awesome),
          label: Text(context.l10n.ask_claude),
        ),
        OutlinedButton.icon(
          onPressed: () => onNewTerminal(context),
          icon: const Icon(Icons.terminal),
          label: Text(context.l10n.new_terminal),
        ),
      ],
      overviewBuilder: (context, overview) {
        return ListenableBuilder(
          listenable: broadcastController.store,
          builder: (context, child) {
            return broadcastController.store.isOpen
                ? BroadcastPage(controller: broadcastController)
                : overview;
          },
        );
      },
      tabCardBuilder: (context, chat) {
        return AgentChatCardWidget(
          chat: chat,
          onOpen: () => controller.selectSession(chat.id),
          onClose: () => controller.closeChat(chat.id),
        );
      },
      tabBuilder: (context, chat) {
        final chatController = AgentChatController(
          controller.settings,
          store: chat,
        );

        return AgentChatComponent(
          store: chat,
          onSend: () => onSendAndGoBack(chatController),
          onSendAndStay: chatController.send,
          onAnswer: chatController.answer,
          onToggleTool: chatController.toggleToolOutput,
          onToggleGroup: chatController.toggleGroup,
          onCopy: chatController.copy,
          onStop: chatController.interrupt,
          onToggleAutoMode: chatController.toggleAutoMode,
        );
      },
    );
  }
}
