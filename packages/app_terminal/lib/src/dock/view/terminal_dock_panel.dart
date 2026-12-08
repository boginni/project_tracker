import 'package:flutter/material.dart';

import '../../view/terminal_pane.dart';
import '../dock_section_enum.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels.dart';
import '../terminal_dock_store.dart';
import 'flutter_run_controls.dart';
import 'terminal_dock_empty.dart';
import 'terminal_session_tab.dart';

class TerminalDockPanel<T extends DockTab> extends StatelessWidget {
  const TerminalDockPanel({
    super.key,
    required this.controller,
    required this.tabBuilder,
    required this.onCloseTab,
    this.tabIcon,
    this.actions = const [],
    this.emptyActions = const [],
    this.labels = const TerminalDockLabels(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabBuilder;
  final ValueSetter<String> onCloseTab;
  final IconData? tabIcon;
  final List<Widget> actions;
  final List<Widget> emptyActions;
  final TerminalDockLabels labels;

  TerminalDockStore<T> get store => controller.store;

  @override
  Widget build(BuildContext context) {
    final section = store.section;
    final sessions = store.sessionsIn(section);
    final tabs = store.tabsIn(section);
    int countIn(DockSectionEnum section) =>
        store.sessionsIn(section).length + store.tabsIn(section).length;
    final active = store.activeSession;
    final activeTab = store.activeTab;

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
                      '${labels.agents} (${countIn(DockSectionEnum.agents)})',
                    ),
                  ),
                  ButtonSegment(
                    value: DockSectionEnum.runs,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      '${labels.runs} (${countIn(DockSectionEnum.runs)})',
                    ),
                  ),
                ],
                selected: {section},
                onSelectionChanged: (selected) =>
                    controller.selectSection(selected.single),
              ),
              const Spacer(),
              ...actions,
              IconButton(
                tooltip: labels.hideTerminals,
                onPressed: controller.togglePanel,
                icon: const Icon(Icons.keyboard_double_arrow_right),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            itemCount: sessions.length + tabs.length,
            separatorBuilder: (context, index) => const SizedBox(width: 4),
            itemBuilder: (context, index) {
              if (index >= sessions.length) {
                final tab = tabs[index - sessions.length];

                return TerminalSessionTab(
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

              return TerminalSessionTab(
                title: session.title,
                isActive: session.id == active?.id,
                exitCode: store.exitCodeOf(session.id),
                labels: labels,
                onSelect: () => controller.selectSession(session.id),
                onClose: () => controller.closeSession(session.id),
              );
            },
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: activeTab != null
              ? KeyedSubtree(
                  key: ValueKey(activeTab.id),
                  child: tabBuilder(context, activeTab),
                )
              : active == null && section == DockSectionEnum.runs
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(labels.noRunsYet, textAlign: TextAlign.center),
                  ),
                )
              : active == null
              ? TerminalDockEmpty(
                  failure: store.failure,
                  actions: emptyActions,
                  labels: labels,
                )
              : TerminalPane(
                  session: active,
                  key: ValueKey(active.id),
                  autofocus: true,
                  readOnly: store.exitCodeOf(active.id) != null,
                  labels: labels.pane,
                  showInputBar: true,
                  toolbar: store.runCommandOf(active.id) == null
                      ? null
                      : FlutterRunControls(
                          isRunning: store.exitCodeOf(active.id) == null,
                          labels: labels,
                          onKey: (key) => controller.sendKey(active.id, key),
                          onRunAgain: () => controller.runAgain(active.id),
                        ),
                ),
        ),
      ],
    );
  }
}
