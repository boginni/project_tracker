import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_action_result_entity.dart';

class GitResultsBannerWidget extends StatelessWidget {
  const GitResultsBannerWidget({
    super.key,
    required this.results,
    required this.onDismiss,
  });

  final List<GitActionResultEntity> results;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final failed = results.where((result) => !result.isSuccess).toList();

    return Material(
      color: failed.isEmpty
          ? colorScheme.primaryContainer
          : colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    context.l10n.x_of_y_succeeded(
                      results.length - failed.length,
                      results.length,
                    ),
                  ),
                  for (final result in failed)
                    SelectableText(
                      '${result.projectName}: ${result.output}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l10n.close,
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
