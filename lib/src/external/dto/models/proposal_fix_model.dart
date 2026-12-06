import '../../../domain/dto/entities/proposal_fix_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import '../../../domain/dto/enums/fix_status_enum.dart';

class ProposalFixModel extends ProposalFixEntity {
  const ProposalFixModel({
    required super.project,
    required super.mode,
    required super.status,
    super.summary,
    super.updatedAt,
  });

  factory ProposalFixModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackProject,
  }) {
    return ProposalFixModel(
      project: json['project'] as String? ?? fallbackProject,
      mode: json['mode'] == 'refactor' ? FixMode.refactor : FixMode.harness,
      status: switch (json['status']) {
        'requested' => FixStatus.requested,
        'done' => FixStatus.done,
        _ => FixStatus.failed,
      },
      summary: json['summary'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static Map<String, dynamic> requestJson({
    required String project,
    required FixMode mode,
    required DateTime requestedAt,
  }) {
    return {
      'project': project,
      'mode': mode.name,
      'status': FixStatus.requested.name,
      'summary': '',
      'updatedAt': requestedAt.toIso8601String(),
    };
  }
}
