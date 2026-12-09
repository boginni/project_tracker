import '../../../domain/dto/entities/harness_proposal_entity.dart';
import '../../../domain/dto/enums/proposal_status_enum.dart';
import '../../../domain/dto/enums/harness_scope_kind_enum.dart';

class HarnessProposalModel extends HarnessProposalEntity {
  const HarnessProposalModel({
    required super.id,
    required super.title,
    required super.status,
    required super.documentPath,
    required super.document,
    super.createdAt,
    super.scopeKind,
    super.scopeId,
    super.version,
  });

  factory HarnessProposalModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
    required String documentPath,
    required String document,
  }) {
    final id = json['id'] as String? ?? fallbackId;
    final scope = json['scope'];
    final scopeMap = scope is Map<String, dynamic> ? scope : const {};

    return HarnessProposalModel(
      id: id,
      title: json['title'] as String? ?? titleOf(document) ?? id,
      status: switch (json['status']) {
        'draft' => ProposalStatusEnum.draft,
        'applied' => ProposalStatusEnum.applied,
        'rejected' => ProposalStatusEnum.rejected,
        _ => ProposalStatusEnum.open,
      },
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      scopeKind: switch (scopeMap['kind']) {
        'setup' => HarnessScopeKindEnum.setup,
        'group' => HarnessScopeKindEnum.group,
        _ => HarnessScopeKindEnum.all,
      },
      scopeId: scopeMap['id'] as String?,
      version: json['version'] as String?,
      documentPath: documentPath,
      document: document,
    );
  }

  static String? titleOf(String document) {
    for (final line in document.split('\n')) {
      if (line.startsWith('# ')) {
        return line.substring(2).trim();
      }
    }

    return null;
  }

  static Map<String, dynamic> newJson({
    required String id,
    required String title,
    required DateTime createdAt,
    ProposalStatusEnum status = ProposalStatusEnum.open,
  }) {
    return {
      'id': id,
      'title': title,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
