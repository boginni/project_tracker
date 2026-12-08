import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/material.dart';

import '../controllers/dock_section_enum.dart';
import '../controllers/terminal_controller.dart';
import '../controllers/terminal_store.dart';
import '../../agent_chat/components/agent_chat_component.dart';
import '../../agent_chat/controllers/agent_chat_controller.dart';
import 'flutter_run_controls_widget.dart';
import 'terminal_empty_component.dart';
import 'terminal_pane_labels_builder.dart';
import 'terminal_session_tab.dart';

class TerminalPanelComponent extends StatelessWidget {
  const TerminalPanelComponent({
    super.key,
    required this.controller,
  });

  final TerminalController controller;

  TerminalStore get store => controller.store;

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
    final section = store.section;
    final sessions = store.sessionsIn(section);
    final chats = store.chatsIn(section);
    int countIn(DockSectionEnum section) =>
        store.sessionsIn(section).length + store.chatsIn(section).length;
    final active = store.activeSession;
    final activeChat = store.activeChat;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
          child: Row(
            children: [
              SegmentedButton<DockSectionEnum>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
                segments: [
                  ButtonSegment(
                    value: DockSectionEnum.agents,
                    icon: const Icon(Icons.smart_toy_outlined),
                    label: Text(
                      '${context.l10n.agents} '
                      '(${countIn(DockSectionEnum.agents)})',
                    ),
                  ),
                  ButtonSegment(
                    value: DockSectionEnum.runs,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      '${context.l10n.runs} (${countIn(DockSectionEnum.runs)})',
                    ),
                  ),
                ],
                selected: {section},
                onSelectionChanged: (selected) =>
                    controller.selectSection(selected.single),
              ),
              const Spacer(),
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
              IconButton(
                tooltip: context.l10n.hide_terminals,
                onPressed: controller.togglePanel,
                icon: const Icon(Icons.keyboard_double_arrow_right),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  itemCount: sessions.length + chats.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 4),
                  itemBuilder: (context, index) {
                    if (index >= sessions.length) {
                      final chat = chats[index - sessions.length];

                      return TerminalSessionTab(
                        title: chat.title,
                        icon: Icons.forum_outlined,
                        isActive: chat.id == activeChat?.id,
                        exitCode: null,
                        onSelect: () => controller.selectSession(chat.id),
                        onClose: () => controller.closeChat(chat.id),
                      );
                    }

                    final session = sessions[index];

                    return TerminalSessionTab(
                      title: session.title,
                      isActive: session.id == active?.id,
                      exitCode: store.exitCodeOf(session.id),
                      onSelect: () => controller.selectSession(session.id),
                      onClose: () => controller.closeSession(session.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: activeChat != null
              ? AgentChatComponent(
                  key: ValueKey(activeChat.id),
                  store: activeChat,
                  onSend: AgentChatController(store: activeChat).send,
                  onAnswer: AgentChatController(store: activeChat).answer,
                  onToggleTool: AgentChatController(
                    store: activeChat,
                  ).toggleToolOutput,
                  onToggleGroup: AgentChatController(
                    store: activeChat,
                  ).toggleGroup,
                  onCopy: AgentChatController(store: activeChat).copy,
                  onStop: AgentChatController(store: activeChat).interrupt,
                  onToggleAutoMode: AgentChatController(
                    store: activeChat,
                  ).toggleAutoMode,
                )
              : active == null && section == DockSectionEnum.runs
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      context.l10n.no_runs_yet_hint,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : active == null
              ? TerminalEmptyComponent(
                  failure: store.failure,
                  onNewTerminal: () => onNewTerminal(context),
                  onAskClaude: () => onAskClaude(context),
                )
              : TerminalPane(
                  session: active,
                  key: ValueKey(active.id),
                  autofocus: true,
                  readOnly: store.exitCodeOf(active.id) != null,
                  labels: terminalPaneLabels(context),
                  showInputBar: true,
                  toolbar: store.flutterRunCommandOf(active.id) == null
                      ? null
                      : FlutterRunControlsWidget(
                          isRunning: store.exitCodeOf(active.id) == null,
                          onKey: (key) => controller.sendKey(active.id, key),
                          onRunAgain: () => controller.runAgain(active.id),
                        ),
                ),
        ),
      ],
    );
  }
}
