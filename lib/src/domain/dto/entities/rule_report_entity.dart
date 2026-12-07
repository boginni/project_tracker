import '../enums/rule_report_status_enum.dart';
import 'harness_change_entity.dart';
import 'refactor_need_entity.dart';

class RuleReportEntity {
  final String ruleId;
  final String projectName;
  final RuleReportStatusEnum status;
  final String summary;
  final List<HarnessChangeEntity> changes;
  final RefactorNeedEntity? refactor;
  final DateTime? updatedAt;

  const RuleReportEntity({
    required this.ruleId,
    required this.projectName,
    required this.status,
    required this.summary,
    required this.changes,
    this.refactor,
    this.updatedAt,
  });

  bool get isLayerReport => projectName.startsWith('@');
}
