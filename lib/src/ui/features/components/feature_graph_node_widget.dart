import 'package:flutter/material.dart';

class FeatureGraphNodeWidget extends StatelessWidget {
  const FeatureGraphNodeWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tooltip,
    required this.isSelected,
    required this.isDimmed,
    required this.isEmphasized,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String tooltip;
  final bool isSelected;
  final bool isDimmed;
  final bool isEmphasized;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final unselectedColor = isEmphasized
        ? colors.surfaceContainerHigh
        : colors.surfaceContainerLow;

    final node = Material(
      color: isSelected ? colors.primaryContainer : unselectedColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? colors.primary : colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: isEmphasized ? FontWeight.w600 : null,
                  ),
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return AnimatedOpacity(
      opacity: isDimmed ? 0.35 : 1,
      duration: const Duration(milliseconds: 150),
      child: tooltip.isEmpty ? node : Tooltip(message: tooltip, child: node),
    );
  }
}
