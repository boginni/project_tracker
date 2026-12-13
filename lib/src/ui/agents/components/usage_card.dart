import 'package:flutter/material.dart';

import '../../../domain/dto/entities/token_usage_entity.dart';
import 'token_count_widget.dart';

class UsageCard extends StatelessWidget {
  const UsageCard({
    super.key,
    required this.label,
    required this.usage,
    this.emphasized = false,
  });

  final String label;
  final TokenUsageEntity usage;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: emphasized ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: theme.textTheme.labelMedium),
            TokenCountWidget(usage: usage, style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
