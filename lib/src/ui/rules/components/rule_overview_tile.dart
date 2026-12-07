import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/rule_overview_entity.dart';
import '../../../domain/dto/enums/rule_report_status_enum.dart';
import '../../../domain/dto/enums/rule_scope_kind_enum.dart';

class RuleOverviewTile extends StatelessWidget {
  const RuleOverviewTile({
    super.key,
    required this.overview,
    required this.onTap,
  });

  final RuleOverviewEntity overview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rule = overview.rule;
    final failed = overview.reports
        .where(
          (report) => report.status == RuleReportStatusEnum.failed,
        )
        .length;
    final applied = overview.reports.length - failed;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.rule),
        title: Text(rule.title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                rule.statement,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusChipWidget(
                    label: switch (rule.scopeKind) {
                      RuleScopeKindEnum.all => context.l10n.all_projects,
                      RuleScopeKindEnum.setup => context.l10n.setup_x(
                        rule.scopeId ?? '',
                      ),
                      RuleScopeKindEnum.group => context.l10n.group_x(
                        rule.scopeId ?? '',
                      ),
                    },
                    tone: StatusToneEnum.neutral,
                    icon: Icons.account_tree_outlined,
                  ),
                  if (rule.createdAt case final createdAt?)
                    StatusChipWidget(
                      label: context.l10n.created_x(
                        DateFormat.yMMMd(locale).format(createdAt),
                      ),
                      tone: StatusToneEnum.neutral,
                    ),
                  if (applied > 0)
                    StatusChipWidget(
                      label: context.l10n.x_applied(applied),
                      tone: StatusToneEnum.positive,
                    ),
                  if (overview.pendingProjects.isNotEmpty)
                    StatusChipWidget(
                      label: context.l10n.x_pending(
                        overview.pendingProjects.length,
                      ),
                      tone: StatusToneEnum.neutral,
                      icon: Icons.schedule,
                    ),
                  if (overview.refactorsNeeded > 0)
                    StatusChipWidget(
                      label: context.l10n.x_need_refactor(
                        overview.refactorsNeeded,
                      ),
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
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
