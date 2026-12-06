import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/terminal_controller.dart';
import 'terminal_panel_component.dart';
import 'terminal_resize_handle.dart';

class TerminalDockComponent extends StatelessWidget {
  const TerminalDockComponent({
    super.key,
    required this.controller,
    required this.child,
  });

  final TerminalController controller;
  final Widget child;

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
                      child: TerminalPanelComponent(controller: controller),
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
