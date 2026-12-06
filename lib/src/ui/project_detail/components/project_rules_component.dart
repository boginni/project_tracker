import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_rule_status_entity.dart';
import 'project_rule_status_chip.dart';

class ProjectRulesComponent extends StatelessWidget {
  const ProjectRulesComponent({
    super.key,
    required this.rules,
    required this.onTap,
  });

  final List<ProjectRuleStatusEntity> rules;
  final ValueSetter<ProjectRuleStatusEntity> onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.rules, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        if (rules.isEmpty) Text(context.l10n.no_rules_yet),
        for (final status in rules)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              onTap: () => onTap(status),
              title: Text(status.rule.title),
              subtitle: switch (status.report) {
                null => Text(context.l10n.not_visited_yet_ask_claude_to_sync),
                final report => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    if (report.summary.isNotEmpty) Text(report.summary),
                    if (report.refactor case final refactor?)
                      Text(
                        '${context.l10n.needs_refactor} · '
                        '${context.l10n.x_files_affected(refactor.affectedFiles)}',
                        style: TextStyle(color: colorScheme.tertiary),
                      ),
                  ],
                ),
              },
              trailing: ProjectRuleStatusChip(status: status.report?.status),
            ),
          ),
      ],
    );
  }
}
