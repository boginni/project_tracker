import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/enums/deviation_severity_enum.dart';
import '../../../domain/dto/enums/sync_report_status_enum.dart';
import '../../../domain/dto/enums/sync_verdict_enum.dart';
import 'sync_refactors_component.dart';

class SyncVerdictsCard extends StatelessWidget {
  const SyncVerdictsCard({
    super.key,
    required this.detail,
    required this.refactorSelection,
    required this.onToggleAllRefactors,
    required this.onStartRefactors,
  });

  final SyncDetailEntity detail;
  final Set<String> refactorSelection;
  final VoidCallback onToggleAllRefactors;
  final VoidCallback onStartRefactors;

  @override
  Widget build(BuildContext context) {
    final reports = [
      for (final syncProject in detail.projects) ?syncProject.report,
    ];
    final running = detail.runningCount;
    final stopped = detail.stoppedCount;
    final failed = detail.countWithStatus(SyncReportStatusEnum.failed);
    final major = reports.fold(
      0,
      (total, report) =>
          total + report.deviationsOf(DeviationSeverityEnum.major),
    );
    final minor = reports.fold(
      0,
      (total, report) =>
          total + report.deviationsOf(DeviationSeverityEnum.minor),
    );
    final fine = reports.fold(
      0,
      (total, report) =>
          total + report.deviationsOf(DeviationSeverityEnum.fine),
    );
    final refactors = reports.where((report) => report.needsRefactor).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusChipWidget(
                  label: context.l10n.x_in_line(
                    detail.countOf(SyncVerdictEnum.inLine),
                  ),
                  tone: StatusToneEnum.positive,
                ),
                StatusChipWidget(
                  label: context.l10n.x_drifting(
                    detail.countOf(SyncVerdictEnum.drifting),
                  ),
                  tone: StatusToneEnum.warning,
                ),
                StatusChipWidget(
                  label: context.l10n.x_out_of_line(
                    detail.countOf(SyncVerdictEnum.outOfLine),
                  ),
                  tone: StatusToneEnum.negative,
                ),
                if (running > 0)
                  StatusChipWidget(
                    label: context.l10n.x_running(running),
                    tone: StatusToneEnum.neutral,
                    icon: Icons.hourglass_top,
                  ),
                if (stopped > 0)
                  StatusChipWidget(
                    label: context.l10n.x_stopped(stopped),
                    tone: StatusToneEnum.negative,
                    icon: Icons.error_outline,
                  ),
                if (failed > 0)
                  StatusChipWidget(
                    label: context.l10n.x_failed(failed),
                    tone: StatusToneEnum.negative,
                  ),
              ],
            ),
            Text(
              context.l10n.deviations_x_major_y_minor_z_fine(
                major,
                minor,
                fine,
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (refactors > 0)
              SyncRefactorsComponent(
                refactorCount: refactors,
                selectedCount: refactorSelection.length,
                onToggleAll: onToggleAllRefactors,
                onStart: onStartRefactors,
              ),
          ],
        ),
      ),
    );
  }
}
