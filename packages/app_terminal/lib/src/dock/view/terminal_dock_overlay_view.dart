import 'package:flutter/material.dart';

import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'terminal_dock_panel_view.dart';
import 'terminal_resize_handle_widget.dart';

/// Goes in an [OverlayEntry] above the pages, never around them, so what
/// happens in the dock stays in the dock. `TerminalDockSpaceView` makes the
/// pages leave it room.
class TerminalDockOverlayView<T extends DockTab> extends StatelessWidget {
  const TerminalDockOverlayView({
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

  @override
  Widget build(BuildContext context) {
    final store = controller.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.isOpen == false) {
          return const SizedBox.shrink();
        }

        return Align(
          alignment: Alignment.centerRight,
          child: ValueListenableBuilder(
            valueListenable: store.panelWidthListenable,
            builder: (context, width, panel) {
              return SizedBox(
                width: store.fittedWidth(
                  width,
                  windowWidth: MediaQuery.sizeOf(context).width,
                ),
                height: double.infinity,
                child: panel,
              );
            },
            child: RepaintBoundary(
              child: FocusScope(
                child: Material(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TerminalResizeHandleWidget(
                        onDrag: controller.resizePanel,
                        onDragEnd: controller.finishResizingPanel,
                      ),
                      Expanded(
                        child: TerminalDockPanelView<T>(
                          controller: controller,
                          tabBuilder: tabBuilder,
                          tabCardBuilder: tabCardBuilder,
                          onCloseTab: onCloseTab,
                          overviewBuilder: overviewBuilder,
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
