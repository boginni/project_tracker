import '../../../domain/dto/entities/harness_change_entity.dart';
import '../../../domain/dto/entities/refactor_need_entity.dart';
import '../../../domain/dto/entities/rule_report_entity.dart';
import '../../../domain/dto/enums/rule_report_status_enum.dart';

class RuleReportModel extends RuleReportEntity {
  const RuleReportModel({
    required super.ruleId,
    required super.projectName,
    required super.status,
    required super.summary,
    required super.changes,
    super.refactor,
    super.updatedAt,
  });

  factory RuleReportModel.fromJson(
    Map<String, dynamic> json, {
    required String ruleId,
    required String fallbackProjectName,
  }) {
    final changes = json['changes'] as List<dynamic>? ?? [];

    return RuleReportModel(
      ruleId: ruleId,
      projectName: json['project'] as String? ?? fallbackProjectName,
      status: _statusFromJson(json['status'] as String?),
      summary: json['summary'] as String? ?? '',
      changes: [
        for (final change in changes.whereType<Map<String, dynamic>>())
          HarnessChangeEntity(
            file: change['file'] as String? ?? '',
            description: change['description'] as String? ?? '',
          ),
      ],
      refactor: _refactorFromJson(json['refactor']),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static RuleReportStatusEnum _statusFromJson(String? value) {
    return switch (value) {
      'applied' => RuleReportStatusEnum.applied,
      'already_covered' => RuleReportStatusEnum.alreadyCovered,
      'not_applicable' => RuleReportStatusEnum.notApplicable,
      _ => RuleReportStatusEnum.failed,
    };
  }

  static RefactorNeedEntity? _refactorFromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      return null;
    }

    if (value['needed'] != true) {
      return null;
    }

    final examples = value['examples'] as List<dynamic>? ?? [];

    return RefactorNeedEntity(
      summary: value['summary'] as String? ?? '',
      affectedFiles: (value['affectedFiles'] as num?)?.toInt() ?? 0,
      examples: examples.whereType<String>().toList(),
      suggestion: value['suggestion'] as String? ?? '',
    );
  }
}
