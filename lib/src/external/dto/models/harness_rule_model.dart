import '../../../domain/dto/entities/harness_rule_entity.dart';
import '../../../domain/dto/enums/rule_scope_kind_enum.dart';

class HarnessRuleModel extends HarnessRuleEntity {
  const HarnessRuleModel({
    required super.id,
    required super.title,
    required super.statement,
    required super.interpretation,
    super.createdAt,
    super.scopeKind,
    super.scopeId,
  });

  factory HarnessRuleModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
  }) {
    final id = json['id'] as String? ?? fallbackId;
    final scope = json['scope'];
    final scopeMap = scope is Map<String, dynamic> ? scope : const {};

    return HarnessRuleModel(
      id: id,
      title: json['title'] as String? ?? id,
      statement: json['statement'] as String? ?? '',
      interpretation: json['interpretation'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      scopeKind: switch (scopeMap['kind']) {
        'setup' => RuleScopeKindEnum.setup,
        'group' => RuleScopeKindEnum.group,
        _ => RuleScopeKindEnum.all,
      },
      scopeId: scopeMap['id'] as String?,
    );
  }
}
