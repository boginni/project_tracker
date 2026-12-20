import 'package:flutter/material.dart';

import '../terminal_dock_labels_entity.dart';

class TerminalSessionCardWidget extends StatelessWidget {
  const TerminalSessionCardWidget({
    super.key,
    required this.title,
    required this.exitCode,
    required this.onOpen,
    required this.onClose,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final String title;
  final int? exitCode;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final exitCode = this.exitCode;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onOpen,
        leading: const Icon(Icons.terminal),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          exitCode == null ? labels.running : labels.exited(exitCode),
        ),
        trailing: IconButton(
          tooltip: labels.closeTerminal,
          onPressed: onClose,
          icon: const Icon(Icons.close),
        ),
      ),
    );
  }
}
