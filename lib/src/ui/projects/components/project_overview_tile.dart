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
          (report) => report.status != RuleReportStatus.failed,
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
                  tone: StatusTone.neutral,
                  icon: Icons.account_tree_outlined,
                ),
              if (overview.lineage.setup != null && overview.lineage.isOutdated)
                StatusChipWidget(
                  label: overview.lineage.neverSynced
                      ? context.l10n.never_synced
                      : context.l10n.x_versions_behind(
                          overview.lineage.versionsBehind,
                        ),
                  tone: StatusTone.warning,
                  icon: Icons.sync_problem,
                ),
              if (!harness.folderExists)
                StatusChipWidget(
                  label: context.l10n.folder_not_found,
                  tone: StatusTone.negative,
                )
              else if (!harness.hasClaudeMd)
                StatusChipWidget(
                  label: context.l10n.no_claude_md,
                  tone: StatusTone.warning,
                ),
              StatusChipWidget(
                label: context.l10n.x_harness_files(harness.files.length),
                tone: StatusTone.neutral,
              ),
              if (hasUncommitted)
                StatusChipWidget(
                  label: context.l10n.uncommitted,
                  tone: StatusTone.warning,
                ),
              if (applied > 0)
                StatusChipWidget(
                  label: context.l10n.x_applied(applied),
                  tone: StatusTone.positive,
                ),
              if (overview.pendingRules > 0)
                StatusChipWidget(
                  label: context.l10n.x_pending(overview.pendingRules),
                  tone: StatusTone.neutral,
                  icon: Icons.schedule,
                ),
              if (overview.refactorsNeeded > 0)
                StatusChipWidget(
                  label: context.l10n.x_need_refactor(overview.refactorsNeeded),
                  tone: StatusTone.warning,
                  icon: Icons.construction,
                ),
              if (failed > 0)
                StatusChipWidget(
                  label: context.l10n.x_failed(failed),
                  tone: StatusTone.negative,
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
