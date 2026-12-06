import 'harness_rule_entity.dart';
import 'rule_report_entity.dart';

class ProjectRuleStatusEntity {
  final HarnessRuleEntity rule;
  final RuleReportEntity? report;

  const ProjectRuleStatusEntity({
    required this.rule,
    this.report,
  });
}
