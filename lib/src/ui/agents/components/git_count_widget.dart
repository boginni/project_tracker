import 'package:flutter/material.dart';

class GitCountWidget extends StatelessWidget {
  const GitCountWidget({
    super.key,
    required this.icon,
    required this.count,
    required this.tooltip,
    required this.color,
  });

  final IconData icon;
  final int count;
  final String tooltip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shownColor = count == 0 ? theme.colorScheme.outline : color;

    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 18, color: shownColor),
          Text(
            '$count',
            style: theme.textTheme.titleMedium?.copyWith(color: shownColor),
          ),
        ],
      ),
    );
  }
}
