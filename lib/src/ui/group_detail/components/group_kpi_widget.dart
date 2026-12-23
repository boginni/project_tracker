import 'package:flutter/material.dart';

class GroupKpiWidget extends StatelessWidget {
  const GroupKpiWidget({
    super.key,
    required this.count,
    required this.label,
    required this.icon,
    this.isWarning = false,
  });

  /// Null while the counts load.
  final int? count;
  final String label;
  final IconData icon;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = this.count;
    final countColor = isWarning
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final color = count == null || count == 0
        ? theme.colorScheme.onSurfaceVariant
        : countColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Icon(icon, color: color),
            Text(
              count == null ? '…' : '$count',
              style: theme.textTheme.displaySmall?.copyWith(color: color),
            ),
            Text(label, style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}
