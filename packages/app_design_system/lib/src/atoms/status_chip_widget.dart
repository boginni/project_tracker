import 'package:flutter/material.dart';

import 'status_tone_enum.dart';

class StatusChipWidget extends StatelessWidget {
  const StatusChipWidget({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final StatusToneEnum tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final background = switch (tone) {
      StatusToneEnum.positive => colorScheme.primaryContainer,
      StatusToneEnum.neutral => colorScheme.surfaceContainerHighest,
      StatusToneEnum.warning => colorScheme.tertiaryContainer,
      StatusToneEnum.negative => colorScheme.errorContainer,
    };

    final foreground = switch (tone) {
      StatusToneEnum.positive => colorScheme.onPrimaryContainer,
      StatusToneEnum.neutral => colorScheme.onSurfaceVariant,
      StatusToneEnum.warning => colorScheme.onTertiaryContainer,
      StatusToneEnum.negative => colorScheme.onErrorContainer,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (icon case final icon?) Icon(icon, size: 14, color: foreground),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
