import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import '../../../domain/dto/enums/rule_report_status_enum.dart';

class ProjectOverviewTile extends StatelessWidget {
  const ProjectOverviewTile({
    super.key,
    required this.overview,
    required this.onTap,
  });

  final ProjectOverviewEntity overview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final harness = overview.harness;
    final applied = overview.reports
        .where(
          (report) => report.status != RuleReportStatusEnum.failed,
        )
        .length;
    final failed = overview.reports.length - applied;
    final hasUncommitted = harness.files.any(
      (file) => file.hasUncommittedChanges,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          harness.folderExists ? Icons.folder_outlined : Icons.folder_off,
        ),
        title: Text(overview.project.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (overview.lineage.setup case final setup?)
                StatusChipWidget(
                  label: [
                    setup.name,
                    ?overview.lineage.group?.name,
                  ].join(' › '),
                  tone: StatusToneEnum.neutral,
                  icon: Icons.account_tree_outlined,
                ),
              if (overview.lineage.setup != null && overview.lineage.isOutdated)
                StatusChipWidget(
                  label: overview.lineage.neverSynced
                      ? context.l10n.never_synced
                      : context.l10n.x_versions_behind(
                          overview.lineage.versionsBehind,
                        ),
                  tone: StatusToneEnum.warning,
                  icon: Icons.sync_problem,
                ),
              if (!harness.folderExists)
                StatusChipWidget(
                  label: context.l10n.folder_not_found,
                  tone: StatusToneEnum.negative,
                )
              else if (!harness.hasClaudeMd)
                StatusChipWidget(
                  label: context.l10n.no_claude_md,
                  tone: StatusToneEnum.warning,
                ),
              StatusChipWidget(
                label: context.l10n.x_harness_files(harness.files.length),
                tone: StatusToneEnum.neutral,
              ),
              if (hasUncommitted)
                StatusChipWidget(
                  label: context.l10n.uncommitted,
                  tone: StatusToneEnum.warning,
                ),
              if (applied > 0)
                StatusChipWidget(
                  label: context.l10n.x_applied(applied),
                  tone: StatusToneEnum.positive,
                ),
              if (overview.pendingRules > 0)
                StatusChipWidget(
                  label: context.l10n.x_pending(overview.pendingRules),
                  tone: StatusToneEnum.neutral,
                  icon: Icons.schedule,
                ),
              if (overview.refactorsNeeded > 0)
                StatusChipWidget(
                  label: context.l10n.x_need_refactor(overview.refactorsNeeded),
                  tone: StatusToneEnum.warning,
                  icon: Icons.construction,
                ),
              if (failed > 0)
                StatusChipWidget(
                  label: context.l10n.x_failed(failed),
                  tone: StatusToneEnum.negative,
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
