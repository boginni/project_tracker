import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'terminal_dock_panel_view.dart';
import 'terminal_resize_handle_widget.dart';

class TerminalDockView<T extends DockTab> extends StatelessWidget {
  const TerminalDockView({
    super.key,
    required this.controller,
    required this.tabBuilder,
    required this.onCloseTab,
    required this.child,
    this.tabIcon,
    this.actions = const [],
    this.emptyActions = const [],
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabBuilder;
  final ValueSetter<String> onCloseTab;
  final Widget child;
  final IconData? tabIcon;
  final List<Widget> actions;
  final List<Widget> emptyActions;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.backquote, control: true):
            controller.togglePanel,
      },
      child: ListenableBuilder(
        listenable: controller.store,
        builder: (context, _) {
          return Row(
            children: [
              Expanded(child: child),
              if (controller.store.isOpen) ...[
                TerminalResizeHandleWidget(onDrag: controller.resizePanel),
                SizedBox(
                  width: controller.store.panelWidth,
                  child: Overlay.wrap(
                    child: Material(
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
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
