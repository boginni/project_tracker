import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/enums/deviation_severity_enum.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import '../../../domain/dto/enums/sync_report_status_enum.dart';
import '../../../domain/dto/enums/sync_verdict_enum.dart';

class SyncSummaryComponent extends StatelessWidget {
  const SyncSummaryComponent({
    super.key,
    required this.detail,
    required this.refactorSelection,
    required this.onToggleAllRefactors,
    required this.onStartRefactors,
    required this.onOpenVersion,
  });

  final SyncDetailEntity detail;
  final Set<String> refactorSelection;
  final VoidCallback onToggleAllRefactors;
  final VoidCallback onStartRefactors;
  final ValueSetter<String> onOpenVersion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sync = detail.sync;
    final reports = [
      for (final entry in detail.projects) ?entry.report,
    ];
    final running = detail.countWithStatus(SyncReportStatusEnum.requested);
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(sync.id, style: theme.textTheme.headlineSmall),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusChipWidget(
              label: switch (sync.mode) {
                SyncModeEnum.audit => context.l10n.report_only,
                SyncModeEnum.refactor => context.l10n.check_and_fix,
              },
              tone: StatusToneEnum.neutral,
              icon: Icons.fact_check_outlined,
            ),
            if (sync.createdAt case final createdAt?)
              StatusChipWidget(
                label: DateFormat.yMMMd(locale).add_Hm().format(createdAt),
                tone: StatusToneEnum.neutral,
              ),
            if (sync.version case final version?)
              ActionChip(
                avatar: const Icon(Icons.commit, size: 18),
                label: Text(
                  version.length > 7 ? version.substring(0, 7) : version,
                ),
                onPressed: () => onOpenVersion(version),
              ),
          ],
        ),
        Card(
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
                  style: theme.textTheme.bodyMedium,
                ),
                if (refactors > 0)
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.x_need_refactor(refactors),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      TextButton(
                        onPressed: onToggleAllRefactors,
                        child: Text(context.l10n.select_all),
                      ),
                      FilledButton.icon(
                        onPressed: refactorSelection.isEmpty
                            ? null
                            : onStartRefactors,
                        icon: const Icon(Icons.construction),
                        label: Text(
                          context.l10n.refactor_x_projects(
                            refactorSelection.length,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
