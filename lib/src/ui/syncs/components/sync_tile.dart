import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import '../../../domain/dto/enums/sync_report_status_enum.dart';
import '../../../domain/dto/enums/sync_verdict_enum.dart';

class SyncTile extends StatelessWidget {
  const SyncTile({
    super.key,
    required this.detail,
    required this.onTap,
  });

  final SyncDetailEntity detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sync = detail.sync;
    final running = detail.runningCount;
    final stopped = detail.stoppedCount;
    final failed = detail.countWithStatus(SyncReportStatusEnum.failed);
    final inLine = detail.countOf(SyncVerdictEnum.inLine);
    final drifting = detail.countOf(SyncVerdictEnum.drifting);
    final outOfLine = detail.countOf(SyncVerdictEnum.outOfLine);
    final refactors = detail.projects
        .where((entry) => entry.report?.needsRefactor ?? false)
        .length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.sync_alt),
        title: Text(
          [
            switch (sync.mode) {
              SyncModeEnum.audit => context.l10n.report_only,
              SyncModeEnum.refactor => context.l10n.check_and_fix,
            },
            if (sync.createdAt case final createdAt?)
              DateFormat.yMMMd(locale).add_Hm().format(createdAt),
          ].join(' · '),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusChipWidget(
                label: context.l10n.x_projects(detail.projects.length),
                tone: StatusToneEnum.neutral,
                icon: Icons.folder_outlined,
              ),
              if (running > 0)
                StatusChipWidget(
                  label: context.l10n.x_running(running),
                  tone: StatusToneEnum.neutral,
                  icon: Icons.hourglass_top,
                ),
              if (inLine > 0)
                StatusChipWidget(
                  label: context.l10n.x_in_line(inLine),
                  tone: StatusToneEnum.positive,
                ),
              if (drifting > 0)
                StatusChipWidget(
                  label: context.l10n.x_drifting(drifting),
                  tone: StatusToneEnum.warning,
                ),
              if (outOfLine > 0)
                StatusChipWidget(
                  label: context.l10n.x_out_of_line(outOfLine),
                  tone: StatusToneEnum.negative,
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
              if (refactors > 0)
                StatusChipWidget(
                  label: context.l10n.x_need_refactor(refactors),
                  tone: StatusToneEnum.warning,
                  icon: Icons.construction,
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
