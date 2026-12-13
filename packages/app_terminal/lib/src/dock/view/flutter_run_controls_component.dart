import 'package:flutter/material.dart';

import '../terminal_dock_labels_entity.dart';

class FlutterRunControlsComponent extends StatelessWidget {
  const FlutterRunControlsComponent({
    super.key,
    required this.isRunning,
    required this.onKey,
    required this.onRunAgain,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final bool isRunning;
  final ValueSetter<String> onKey;
  final VoidCallback onRunAgain;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            FilledButton.tonalIcon(
              onPressed: isRunning ? () => onKey('r') : null,
              icon: const Icon(Icons.bolt),
              label: Text(labels.hotReload),
            ),
            OutlinedButton.icon(
              onPressed: isRunning ? () => onKey('R') : null,
              icon: const Icon(Icons.restart_alt),
              label: Text(labels.hotRestart),
            ),
            IconButton(
              tooltip: labels.openDevtools,
              onPressed: isRunning ? () => onKey('v') : null,
              icon: const Icon(Icons.developer_mode),
            ),
            IconButton(
              tooltip: labels.quit,
              onPressed: isRunning ? () => onKey('q') : null,
              icon: const Icon(Icons.stop_circle_outlined),
            ),
            IconButton(
              tooltip: labels.runAgain,
              onPressed: onRunAgain,
              icon: const Icon(Icons.replay),
            ),
          ],
        ),
      ),
    );
  }
}
