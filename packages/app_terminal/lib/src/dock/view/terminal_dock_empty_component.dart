import 'package:flutter/material.dart';

import '../terminal_dock_labels_entity.dart';

class TerminalDockEmptyComponent extends StatelessWidget {
  const TerminalDockEmptyComponent({
    super.key,
    required this.failure,
    required this.actions,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final Object? failure;
  final List<Widget> actions;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              failure == null
                  ? labels.noTerminalsOpen
                  : labels.couldNotStartTerminal(failure),
              textAlign: TextAlign.center,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: actions,
            ),
          ],
        ),
      ),
    );
  }
}
