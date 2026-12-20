import 'package:flutter/material.dart';

import '../dock_section_enum.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'terminal_session_card_widget.dart';

/// The agents section with nothing open: one card per tab and per session.
class TerminalDockCardsView<T extends DockTab> extends StatelessWidget {
  const TerminalDockCardsView({
    super.key,
    required this.controller,
    required this.tabCardBuilder,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabCardBuilder;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final tabs = store.tabsIn(DockSectionEnum.agents);
    final sessions = store.sessionsIn(DockSectionEnum.agents);

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final tab in tabs)
          KeyedSubtree(
            key: ValueKey(tab.id),
            child: tabCardBuilder(context, tab),
          ),

        for (final session in sessions)
          TerminalSessionCardWidget(
            key: ValueKey(session.id),
            title: session.title,
            exitCode: store.exitCodeOf(session.id),
            labels: labels,
            onOpen: () => controller.selectSession(session.id),
            onClose: () => controller.closeSession(session.id),
          ),
      ],
    );
  }
}
