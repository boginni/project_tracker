import 'package:flutter/material.dart';

import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'terminal_dock_panel_view.dart';
import 'terminal_resize_handle_widget.dart';

/// Goes in an [OverlayEntry] above the pages, never around them: opening,
/// resizing or printing in the dock then rebuilds and lays out no page.
class TerminalDockOverlayView<T extends DockTab> extends StatelessWidget {
  const TerminalDockOverlayView({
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

  @override
  Widget build(BuildContext context) {
    final store = controller.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (!store.isOpen) {
          return const SizedBox.shrink();
        }

        return Align(
          alignment: Alignment.centerRight,
          child: ValueListenableBuilder(
            valueListenable: store.panelWidthListenable,
            builder: (context, width, panel) {
              return SizedBox(
                width: width,
                height: double.infinity,
                child: panel,
              );
            },
            child: RepaintBoundary(
              child: FocusScope(
                child: Material(
                  elevation: 8,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TerminalResizeHandleWidget(
                        onDrag: controller.resizePanel,
                      ),
                      Expanded(
                        child: TerminalDockPanelView<T>(
                          controller: controller,
                          tabBuilder: tabBuilder,
                          onCloseTab: onCloseTab,
                          tabIcon: tabIcon,
                          actions: actions,
                          emptyActions: emptyActions,
                          labels: labels,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
