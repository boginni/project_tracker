import 'package:flutter/material.dart';

class ProjectKpiWidget extends StatelessWidget {
  const ProjectKpiWidget({
    super.key,
    required this.count,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isWarning = false,
  });

  final int count;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countColor = isWarning
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final color = count == 0 ? theme.colorScheme.onSurfaceVariant : countColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Icon(icon, color: color),
              Text(
                '$count',
                style: theme.textTheme.displaySmall?.copyWith(color: color),
              ),
              Text(label, style: theme.textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
