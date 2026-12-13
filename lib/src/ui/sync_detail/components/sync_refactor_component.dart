import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/refactor_need_entity.dart';
import '../../../domain/dto/enums/fix_status_enum.dart';
import '../../../domain/dto/entities/sync_report_entity.dart';

class SyncRefactorComponent extends StatelessWidget {
  const SyncRefactorComponent({
    super.key,
    required this.refactor,
    required this.report,
  });

  final RefactorNeedEntity refactor;
  final SyncReportEntity report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            Text(
              context.l10n.suggested_refactor,
              style: theme.textTheme.titleSmall,
            ),
            if (report.refactorStatus case final status?)
              StatusChipWidget(
                label: switch (status) {
                  FixStatusEnum.requested => context.l10n.running,
                  FixStatusEnum.done => context.l10n.done,
                  FixStatusEnum.failed => context.l10n.failed,
                },
                tone: switch (status) {
                  FixStatusEnum.requested => StatusToneEnum.neutral,
                  FixStatusEnum.done => StatusToneEnum.positive,
                  FixStatusEnum.failed => StatusToneEnum.negative,
                },
              ),
          ],
        ),
        SelectableText(
          context.l10n.x_files_y(
            refactor.affectedFiles,
            refactor.summary,
          ),
        ),
        if (refactor.suggestion.isNotEmpty) SelectableText(refactor.suggestion),
        if (report.refactorSummary.isNotEmpty)
          SelectableText(
            report.refactorSummary,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
      ],
    );
  }
}
