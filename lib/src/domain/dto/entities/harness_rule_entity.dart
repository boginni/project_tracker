import '../enums/rule_scope_kind_enum.dart';

class HarnessRuleEntity {
  final String id;
  final String title;
  final String statement;
  final String interpretation;
  final DateTime? createdAt;
  final RuleScopeKindEnum scopeKind;
  final String? scopeId;

  const HarnessRuleEntity({
    required this.id,
    required this.title,
    required this.statement,
    required this.interpretation,
    this.createdAt,
    this.scopeKind = RuleScopeKindEnum.all,
    this.scopeId,
  });

  bool appliesTo({required String? setupId, required String? groupId}) {
    return switch (scopeKind) {
      RuleScopeKindEnum.all => true,
      RuleScopeKindEnum.setup => setupId == scopeId,
      RuleScopeKindEnum.group => groupId == scopeId,
    };
  }
}
