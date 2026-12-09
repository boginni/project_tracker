import '../enums/proposal_status_enum.dart';
import '../enums/harness_scope_kind_enum.dart';

class HarnessProposalEntity {
  final String id;
  final String title;
  final ProposalStatusEnum status;
  final DateTime? createdAt;
  final HarnessScopeKindEnum scopeKind;
  final String? scopeId;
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
    this.scopeKind = HarnessScopeKindEnum.all,
    this.scopeId,
    this.version,
  });
}
