import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_report_entity.dart';
import '../../../domain/dto/enums/sync_report_status_enum.dart';
import '../../../domain/dto/enums/sync_verdict_enum.dart';

class SyncVerdictChip extends StatelessWidget {
  const SyncVerdictChip({
    super.key,
    required this.report,
  });

  final SyncReportEntity? report;

  @override
  Widget build(BuildContext context) {
    final report = this.report;

    return switch ((report?.status, report?.verdict)) {
      (null || SyncReportStatusEnum.requested, _) => StatusChipWidget(
        label: context.l10n.running,
        tone: StatusToneEnum.neutral,
        icon: Icons.hourglass_top,
      ),
      (SyncReportStatusEnum.failed, _) => StatusChipWidget(
        label: context.l10n.failed,
        tone: StatusToneEnum.negative,
      ),
      (_, SyncVerdictEnum.inLine) => StatusChipWidget(
        label: context.l10n.in_line,
        tone: StatusToneEnum.positive,
      ),
      (_, SyncVerdictEnum.drifting) => StatusChipWidget(
        label: context.l10n.drifting,
        tone: StatusToneEnum.warning,
      ),
      (_, SyncVerdictEnum.outOfLine) => StatusChipWidget(
        label: context.l10n.out_of_line,
        tone: StatusToneEnum.negative,
      ),
      (_, null) => StatusChipWidget(
        label: context.l10n.done,
        tone: StatusToneEnum.neutral,
      ),
    };
  }
}
