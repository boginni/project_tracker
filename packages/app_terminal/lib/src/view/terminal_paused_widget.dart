import 'package:flutter/material.dart';

import '../session/terminal_session.dart';
import 'terminal_pane_labels_entity.dart';

class TerminalPausedWidget extends StatelessWidget {
  const TerminalPausedWidget({
    super.key,
    required this.session,
    required this.labels,
  });

  final TerminalSession session;
  final TerminalPaneLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: colorScheme.inverseSurface,
        elevation: 2,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pause_circle_outline,
                size: 16,
                color: colorScheme.onInverseSurface,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labels.outputPausedWhileSelecting,
                  style: TextStyle(color: colorScheme.onInverseSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () async {
                  await session.copySelection();
                  session.clearSelection();
                },
                child: Text(labels.copy),
              ),
              TextButton(
                onPressed: session.clearSelection,
                child: Text(labels.resume),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
