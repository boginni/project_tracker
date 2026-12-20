import 'package:flutter/material.dart';

/// Always the same size, so changing numbers never move the cards around.
class UsageCard extends StatelessWidget {
  const UsageCard({
    super.key,
    required this.label,
    required this.value,
    this.footnote = '',
    this.valueTooltip,
    this.isEmphasized = false,
  });

  static const width = 200.0;
  static const height = 112.0;

  final String label;
  final String value;

  /// The third row; empty keeps its space.
  final String footnote;
  final String? valueTooltip;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueText = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleLarge,
    );

    return SizedBox(
      width: width,
      height: height,
      child: Card(
        margin: EdgeInsets.zero,
        color: isEmphasized ? theme.colorScheme.primaryContainer : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
              if (valueTooltip case final tooltip?)
                Tooltip(message: tooltip, child: valueText)
              else
                valueText,
              Text(
                footnote,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
