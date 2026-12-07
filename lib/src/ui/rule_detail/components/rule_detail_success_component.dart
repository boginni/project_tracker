import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/rule_overview_entity.dart';
import 'pending_project_card.dart';
import 'rule_header_component.dart';
import 'rule_refactor_agents_component.dart';
import 'rule_report_card.dart';

class RuleDetailSuccessComponent extends StatelessWidget {
  const RuleDetailSuccessComponent({
    super.key,
    required this.overview,
    required this.selection,
    required this.onToggleTarget,
    required this.onToggleAllTargets,
    required this.onStartAgents,
  });

  final RuleOverviewEntity overview;
  final Set<String> selection;
  final ValueSetter<String> onToggleTarget;
  final VoidCallback onToggleAllTargets;
  final VoidCallback onStartAgents;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RuleHeaderComponent(rule: overview.rule),
        const SizedBox(height: 24),
        if (overview.refactorTargets.isNotEmpty) ...[
          RuleRefactorAgentsComponent(
            targets: overview.refactorTargets,
            selection: selection,
            onToggle: onToggleTarget,
            onToggleAll: onToggleAllTargets,
            onStartAgents: onStartAgents,
          ),
          const SizedBox(height: 24),
        ],
        if (overview.layerReports.isNotEmpty) ...[
          Text(
            context.l10n.harness_layers,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final report in overview.layerReports)
            RuleReportCard(report: report),
          const SizedBox(height: 16),
          Text(
            context.l10n.projects,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
        for (final project in overview.pendingProjects)
          PendingProjectCard(project: project),
        for (final report in overview.reports) RuleReportCard(report: report),
      ],
    );
  }
}
