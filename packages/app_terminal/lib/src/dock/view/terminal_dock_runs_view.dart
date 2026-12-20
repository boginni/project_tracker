import 'package:flutter/material.dart';

import '../../view/terminal_pane_view.dart';
import '../dock_tab.dart';
import '../terminal_dock_controller.dart';
import '../terminal_dock_labels_entity.dart';
import 'flutter_run_controls_component.dart';
import 'terminal_dock_tabs_view.dart';

class TerminalDockRunsView<T extends DockTab> extends StatelessWidget {
  const TerminalDockRunsView({
    super.key,
    required this.controller,
    required this.onCloseTab,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final TerminalDockController<T> controller;
  final ValueSetter<String> onCloseTab;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final active = store.activeSession;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TerminalDockTabsView<T>(
          controller: controller,
          onCloseTab: onCloseTab,
          labels: labels,
        ),
        const Divider(height: 1),
        Expanded(
          child: active == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(labels.noRunsYet, textAlign: TextAlign.center),
                  ),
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
