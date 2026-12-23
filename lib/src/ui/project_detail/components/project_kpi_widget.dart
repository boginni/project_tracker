import 'package:flutter/material.dart';

class ProjectKpiWidget extends StatelessWidget {
  const ProjectKpiWidget({
    super.key,
    required this.count,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isWarning = false,
    this.isDisabledWhenZero = false,
  });

  final int count;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isWarning;

  /// Whether a zero [count] greys it out and stops its tap.
  final bool isDisabledWhenZero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countColor = isWarning
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final isDisabled = isDisabledWhenZero && count == 0;
    final zeroColor = isDisabled
        ? theme.disabledColor
        : theme.colorScheme.onSurfaceVariant;
    final color = count == 0 ? zeroColor : countColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isDisabled ? null : onTap,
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
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isDisabled ? theme.disabledColor : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
