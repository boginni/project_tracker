import 'package:flutter/material.dart';

import '../terminal_dock_labels_entity.dart';

class TerminalDockBackBarWidget extends StatelessWidget {
  const TerminalDockBackBarWidget({
    super.key,
    required this.title,
    required this.onBack,
    required this.onClose,
    this.labels = const TerminalDockLabelsEntity(),
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final TerminalDockLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconButton(
            tooltip: labels.backToAgents,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          IconButton(
            tooltip: labels.close,
            onPressed: onClose,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
