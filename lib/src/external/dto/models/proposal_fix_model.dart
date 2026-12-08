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
      mode: json['mode'] == 'refactor'
          ? FixModeEnum.refactor
          : FixModeEnum.harness,
      status: switch (json['status']) {
        'requested' => FixStatusEnum.requested,
        'done' => FixStatusEnum.done,
        _ => FixStatusEnum.failed,
      },
      summary: json['summary'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static Map<String, dynamic> requestJson({
    required String project,
    required FixModeEnum mode,
    required DateTime requestedAt,
  }) {
    return {
      'project': project,
      'mode': mode.name,
      'status': FixStatusEnum.requested.name,
      'summary': '',
      'updatedAt': requestedAt.toIso8601String(),
    };
  }
}
