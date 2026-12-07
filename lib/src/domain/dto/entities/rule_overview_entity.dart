import 'harness_rule_entity.dart';
import 'rule_refactor_target_entity.dart';
import 'rule_report_entity.dart';
import 'tracked_project_entity.dart';

class RuleOverviewEntity {
  final HarnessRuleEntity rule;
  final List<RuleReportEntity> reports;
  final List<RuleReportEntity> layerReports;
  final List<TrackedProjectEntity> pendingProjects;
  final List<RuleRefactorTargetEntity> refactorTargets;

  const RuleOverviewEntity({
    required this.rule,
    required this.reports,
    required this.pendingProjects,
    this.layerReports = const [],
    this.refactorTargets = const [],
  });

  int get refactorsNeeded => reports
      .where(
        (report) => report.refactor != null,
      )
      .length;
}
