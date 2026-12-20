import 'package:flutter/material.dart';

import '../dock_section_enum.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import '../terminal_dock_store.dart';
import 'terminal_dock_agents_view.dart';
import 'terminal_dock_runs_view.dart';
import 'terminal_dock_section_field.dart';

class TerminalDockPanelView<T extends DockTab> extends StatelessWidget {
  const TerminalDockPanelView({
    super.key,
    required this.controller,
    required this.tabBuilder,
    required this.tabCardBuilder,
    required this.onCloseTab,
    this.overviewBuilder,
    this.actions = const [],
    this.emptyActions = const [],
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabBuilder;
  final Widget Function(BuildContext context, T tab) tabCardBuilder;
  final ValueSetter<String> onCloseTab;
  final Widget Function(BuildContext context, Widget overview)? overviewBuilder;
  final List<Widget> actions;
  final List<Widget> emptyActions;
  final TerminalDockLabelsEntity labels;

  TerminalDockStore<T> get store => controller.store;

  @override
  Widget build(BuildContext context) {
    int countIn(DockSectionEnum section) =>
        store.sessionsIn(section).length + store.tabsIn(section).length;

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
                section: store.section,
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
        Expanded(
          child: switch (store.section) {
            DockSectionEnum.agents => TerminalDockAgentsView<T>(
              controller: controller,
              tabBuilder: tabBuilder,
              tabCardBuilder: tabCardBuilder,
              onCloseTab: onCloseTab,
              overviewBuilder: overviewBuilder,
              emptyActions: emptyActions,
              labels: labels,
            ),
            DockSectionEnum.runs => TerminalDockRunsView<T>(
              controller: controller,
              onCloseTab: onCloseTab,
              labels: labels,
            ),
          },
        ),
      ],
    );
  }
}
