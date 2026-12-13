import 'package:flutter/material.dart';

import '../terminal_dock_labels_entity.dart';

class TerminalSessionTabWidget extends StatelessWidget {
  const TerminalSessionTabWidget({
    super.key,
    required this.title,
    this.icon,
    required this.isActive,
    required this.exitCode,
    required this.onSelect,
    required this.onClose,
    this.labels = const TerminalDockLabelsEntity(),
    this.maxWidth = 220,
  });

  final String title;
  final IconData? icon;
  final bool isActive;
  final int? exitCode;
  final VoidCallback onSelect;
  final VoidCallback onClose;
  final TerminalDockLabelsEntity labels;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final exitCode = this.exitCode;
    final label = exitCode == null
        ? title
        : '$title · ${labels.exited(exitCode)}';

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Material(
        color: isActive ? colorScheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon case final icon?)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(icon, size: 16),
                  ),
                Flexible(
                  child: Tooltip(
                    message: label,
                    waitDuration: const Duration(milliseconds: 500),
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: exitCode == null ? null : colorScheme.outline,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: labels.closeTerminal,
                  iconSize: 16,
                  visualDensity: VisualDensity.compact,
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
