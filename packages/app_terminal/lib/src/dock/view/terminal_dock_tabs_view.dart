import 'package:flutter/material.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'terminal_session_tab_widget.dart';

class TerminalDockTabsView<T extends DockTab> extends StatelessWidget {
  const TerminalDockTabsView({
    super.key,
    required this.controller,
    required this.onCloseTab,
    this.tabIcon,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final ValueSetter<String> onCloseTab;
  final IconData? tabIcon;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final sessions = store.sessionsIn(store.section);
    final tabs = store.tabsIn(store.section);
    final active = store.activeSession;
    final activeTab = store.activeTab;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        itemCount: sessions.length + tabs.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 4);
        },
        itemBuilder: (context, index) {
          if (index >= sessions.length) {
            final tab = tabs[index - sessions.length];

            return TerminalSessionTabWidget(
              title: tab.title,
              icon: tabIcon,
              isActive: tab.id == activeTab?.id,
              exitCode: null,
              labels: labels,
              onSelect: () => controller.selectSession(tab.id),
              onClose: () => onCloseTab(tab.id),
            );
          }

          final session = sessions[index];

          return TerminalSessionTabWidget(
            title: session.title,
            isActive: session.id == active?.id,
            exitCode: store.exitCodeOf(session.id),
            labels: labels,
            onSelect: () => controller.selectSession(session.id),
            onClose: () => controller.closeSession(session.id),
          );
        },
      ),
    );
  }
}
