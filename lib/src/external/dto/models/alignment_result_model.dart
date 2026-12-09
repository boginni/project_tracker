import '../../../domain/dto/entities/alignment_result_entity.dart';
import '../../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';

class AlignmentResultModel extends AlignmentResultEntity {
  const AlignmentResultModel({
    required super.principleId,
    required super.status,
    super.verdict,
    super.summary,
    super.evidence,
    super.problems,
    super.suggestion,
    super.updatedAt,
  });

  factory AlignmentResultModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackPrincipleId,
  }) {
    List<String> strings(Object? value) => [
      if (value is List<dynamic>)
        for (final item in value.whereType<String>())
          if (item.trim().isNotEmpty) item,
    ];

    return AlignmentResultModel(
      principleId: json['principle'] as String? ?? fallbackPrincipleId,
      status: switch (json['status']) {
        'requested' => AlignmentResultStatusEnum.requested,
        'done' => AlignmentResultStatusEnum.done,
        _ => AlignmentResultStatusEnum.failed,
      },
      verdict: AlignmentVerdictEnum.values.asNameMap()[json['verdict']],
      summary: json['summary'] as String? ?? '',
      evidence: strings(json['evidence']),
      problems: strings(json['problems']),
      suggestion: json['suggestion'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static Map<String, dynamic> requestJson(String principleId) => {
    'principle': principleId,
    'status': 'requested',
    'updatedAt': DateTime.now().toIso8601String(),
  };
}
