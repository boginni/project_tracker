import '../enums/proposal_status_enum.dart';
import '../enums/rule_scope_kind_enum.dart';

class HarnessProposalEntity {
  final String id;
  final String title;
  final ProposalStatus status;
  final DateTime? createdAt;
  final RuleScopeKind scopeKind;
  final String? scopeId;
  final String? ruleId;
  final String? version;
  final String documentPath;
  final String document;

  const HarnessProposalEntity({
    required this.id,
    required this.title,
    required this.status,
    required this.documentPath,
    required this.document,
    this.createdAt,
    this.scopeKind = RuleScopeKind.all,
    this.scopeId,
    this.ruleId,
    this.version,
  });
}
