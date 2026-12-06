import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart' show TerminalView;

import '../controllers/terminal_controller.dart';
import '../controllers/terminal_store.dart';
import 'terminal_empty_component.dart';
import 'terminal_session_tab.dart';

class TerminalPanelComponent extends StatelessWidget {
  const TerminalPanelComponent({
    super.key,
    required this.controller,
  });

  final TerminalController controller;

  TerminalStore get store => controller.store;

  static final _shortcuts = <ShortcutActivator, Intent>{
    const SingleActivator(LogicalKeyboardKey.keyC, control: true, shift: true):
        CopySelectionTextIntent.copy,
    const SingleActivator(LogicalKeyboardKey.keyV, control: true, shift: true):
        const PasteTextIntent(SelectionChangedCause.keyboard),
  };

  Future<void> onNewTerminal(BuildContext context) {
    return controller.openSession(title: context.l10n.shell);
  }

  Future<void> onAskClaude(BuildContext context) {
    return controller.openClaude(title: context.l10n.claude);
  }

  @override
  Widget build(BuildContext context) {
    final sessions = store.sessions;
    final active = store.activeSession;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  itemCount: sessions.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 4),
                  itemBuilder: (context, index) {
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
              IconButton(
                tooltip: context.l10n.ask_claude,
                onPressed: () => onAskClaude(context),
                icon: const Icon(Icons.auto_awesome),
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
        const Divider(height: 1),
        Expanded(
          child: active == null
              ? TerminalEmptyComponent(
                  failure: store.failure,
                  onNewTerminal: () => onNewTerminal(context),
                  onAskClaude: () => onAskClaude(context),
                )
              : TerminalView(
                  active.terminal,
                  key: ValueKey(active.id),
                  autofocus: true,
                  padding: const EdgeInsets.all(8),
                  shortcuts: _shortcuts,
                  readOnly: store.exitCodeOf(active.id) != null,
                ),
        ),
      ],
    );
  }
}
