import 'package:flutter/material.dart';

import '../../view/terminal_pane_view.dart';
import '../dock_section_enum.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import '../terminal_dock_store.dart';
import 'flutter_run_controls_component.dart';
import 'terminal_dock_empty_component.dart';
import 'terminal_dock_section_field.dart';
import 'terminal_dock_tabs_view.dart';

class TerminalDockPanelView<T extends DockTab> extends StatelessWidget {
  const TerminalDockPanelView({
    super.key,
    required this.controller,
    required this.tabBuilder,
    required this.onCloseTab,
    this.tabIcon,
    this.actions = const [],
    this.emptyActions = const [],
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabBuilder;
  final ValueSetter<String> onCloseTab;
  final IconData? tabIcon;
  final List<Widget> actions;
  final List<Widget> emptyActions;
  final TerminalDockLabelsEntity labels;

  TerminalDockStore<T> get store => controller.store;

  @override
  Widget build(BuildContext context) {
    final section = store.section;

    int countIn(DockSectionEnum section) =>
        store.sessionsIn(section).length + store.tabsIn(section).length;
    final active = store.activeSession;
    final activeTab = store.activeTab;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TerminalDockSectionField(
                section: section,
                agentCount: countIn(DockSectionEnum.agents),
                runCount: countIn(DockSectionEnum.runs),
                onSelected: controller.selectSection,
                labels: labels,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...actions,
                  IconButton(
                    tooltip: labels.hideTerminals,
                    onPressed: controller.togglePanel,
                    icon: const Icon(Icons.keyboard_double_arrow_right),
                  ),
                ],
              ),
            ],
          ),
        ),
        TerminalDockTabsView<T>(
          controller: controller,
          onCloseTab: onCloseTab,
          tabIcon: tabIcon,
          labels: labels,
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
              ? TerminalDockEmptyComponent(
                  failure: store.failure,
                  actions: emptyActions,
                  labels: labels,
                )
              : TerminalPaneView(
                  session: active,
                  key: ValueKey(active.id),
                  autofocus: true,
                  readOnly: store.exitCodeOf(active.id) != null,
                  labels: labels.pane,
                  showInputBar: true,
                  toolbar: store.runCommandOf(active.id) == null
                      ? null
                      : FlutterRunControlsComponent(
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
