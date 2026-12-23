import 'package:flutter/material.dart';

import '../../view/terminal_pane_view.dart';
import '../dock_section_enum.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'terminal_dock_back_bar_widget.dart';
import 'terminal_dock_cards_view.dart';
import 'terminal_dock_empty_component.dart';

/// Cards while nothing is open, otherwise the one open tab or session under a
/// bar that leads back to the cards.
class TerminalDockAgentsView<T extends DockTab> extends StatelessWidget {
  const TerminalDockAgentsView({
    super.key,
    required this.controller,
    required this.tabBuilder,
    required this.tabCardBuilder,
    required this.onCloseTab,
    this.overviewBuilder,
    this.emptyActions = const [],
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabBuilder;
  final Widget Function(BuildContext context, T tab) tabCardBuilder;
  final ValueSetter<String> onCloseTab;
  final Widget Function(BuildContext context, Widget overview)? overviewBuilder;
  final List<Widget> emptyActions;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final activeTab = store.activeTab;
    final active = store.activeSession;

    if (activeTab != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListenableBuilder(
            listenable: activeTab is Listenable
                ? activeTab as Listenable
                : const AlwaysStoppedAnimation(0),
            builder: (context, child) {
              return TerminalDockBackBarWidget(
                title: activeTab.title,
                labels: labels,
                onBack: controller.showAgents,
                onClose: () => onCloseTab(activeTab.id),
              );
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(activeTab.id),
              child: tabBuilder(context, activeTab),
            ),
          ),
        ],
      );
    }

    if (active != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TerminalDockBackBarWidget(
            title: active.title,
            labels: labels,
            onBack: controller.showAgents,
            onClose: () => controller.closeSession(active.id),
          ),
          const Divider(height: 1),
          Expanded(
            child: TerminalPaneView(
              session: active,
              key: ValueKey(active.id),
              autofocus: true,
              readOnly: store.exitCodeOf(active.id) != null,
              labels: labels.pane,
              showInputBar: true,
            ),
          ),
        ],
      );
    }

    final isEmpty =
        store.tabsIn(DockSectionEnum.agents).isEmpty &&
        store.sessionsIn(DockSectionEnum.agents).isEmpty;
    final overview = isEmpty
        ? TerminalDockEmptyComponent(
            failure: store.failure,
            actions: emptyActions,
            labels: labels,
          )
        : TerminalDockCardsView<T>(
            controller: controller,
            tabCardBuilder: tabCardBuilder,
            labels: labels,
          );

    return overviewBuilder?.call(context, overview) ?? overview;
  }
}
