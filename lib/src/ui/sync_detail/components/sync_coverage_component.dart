import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_coverage_entity.dart';
import '../../../domain/dto/enums/sync_coverage_result_enum.dart';

class SyncCoverageComponent extends StatelessWidget {
  const SyncCoverageComponent({super.key, required this.coverage});

  final List<SyncCoverageEntity> coverage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final checked = coverage
        .where((item) => item.result != SyncCoverageResultEnum.notChecked)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(
          '${context.l10n.coverage} · '
          '${context.l10n.x_of_y_sections_checked(checked, coverage.length)}',
          style: theme.textTheme.titleSmall,
        ),

        for (final check in coverage)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Tooltip(
                message: switch (check.result) {
                  SyncCoverageResultEnum.followed => context.l10n.followed,
                  SyncCoverageResultEnum.deviates => context.l10n.deviates,
                  SyncCoverageResultEnum.notApplicable =>
                    context.l10n.not_applicable,
                  SyncCoverageResultEnum.notChecked => context.l10n.not_checked,
                },
                child: Icon(
                  switch (check.result) {
                    SyncCoverageResultEnum.followed => Icons.check_circle,
                    SyncCoverageResultEnum.deviates => Icons.error_outline,
                    SyncCoverageResultEnum.notApplicable => Icons.remove,
                    SyncCoverageResultEnum.notChecked => Icons.help_outline,
                  },
                  size: 18,
                  color: switch (check.result) {
                    SyncCoverageResultEnum.followed => Colors.green,
                    SyncCoverageResultEnum.deviates => theme.colorScheme.error,
                    SyncCoverageResultEnum.notApplicable =>
                      theme.colorScheme.onSurfaceVariant,
                    SyncCoverageResultEnum.notChecked =>
                      theme.colorScheme.tertiary,
                  },
                ),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: check.section),
                      if (check.note.isNotEmpty)
                        TextSpan(
                          text: ' · ${check.note}',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
