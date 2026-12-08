import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels.dart';
import 'terminal_dock_panel.dart';
import 'terminal_resize_handle.dart';

class TerminalDock<T extends DockTab> extends StatelessWidget {
  const TerminalDock({
    super.key,
    required this.controller,
    required this.tabBuilder,
    required this.onCloseTab,
    required this.child,
    this.tabIcon,
    this.actions = const [],
    this.emptyActions = const [],
    this.labels = const TerminalDockLabels(),
  });

  final TerminalDockController<T> controller;
  final Widget Function(BuildContext context, T tab) tabBuilder;
  final ValueSetter<String> onCloseTab;
  final Widget child;
  final IconData? tabIcon;
  final List<Widget> actions;
  final List<Widget> emptyActions;
  final TerminalDockLabels labels;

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
                TerminalResizeHandle(onDrag: controller.resizePanel),
                SizedBox(
                  width: controller.store.panelWidth,
                  child: Overlay.wrap(
                    child: Material(
                      child: TerminalDockPanel<T>(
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
