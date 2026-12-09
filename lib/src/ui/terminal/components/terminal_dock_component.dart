import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/material.dart';

import '../../agent_chat/components/agent_chat_component.dart';
import '../../agent_chat/controllers/agent_chat_controller.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../controllers/terminal_controller.dart';
import 'terminal_dock_labels_builder.dart';

class TerminalDockComponent extends StatelessWidget {
  const TerminalDockComponent({
    super.key,
    required this.controller,
    required this.child,
  });

  final TerminalController controller;
  final Widget child;

  Future<void> onNewTerminal(BuildContext context) {
    return controller.openSession(title: context.l10n.shell);
  }

  Future<void> onAskClaude(BuildContext context) {
    return controller.openClaude(title: context.l10n.claude);
  }

  Future<void> onNewChat(BuildContext context) {
    return controller.openChat(title: context.l10n.chat_with_claude);
  }

  @override
  Widget build(BuildContext context) {
    return TerminalDock<AgentChatStore>(
      controller: controller,
      labels: terminalDockLabels(context),
      tabIcon: Icons.forum_outlined,
      onCloseTab: controller.closeChat,
      actions: [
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
      tabBuilder: (context, chat) {
        final chatController = AgentChatController(
          controller.chatSettingsRepository,
          store: chat,
        );

        return AgentChatComponent(
          store: chat,
          onSend: chatController.send,
          onAnswer: chatController.answer,
          onToggleTool: chatController.toggleToolOutput,
          onToggleGroup: chatController.toggleGroup,
          onCopy: chatController.copy,
          onStop: chatController.interrupt,
          onToggleAutoMode: chatController.toggleAutoMode,
        );
      },
      child: child,
    );
  }
}
