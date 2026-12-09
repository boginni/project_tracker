import '../enums/alignment_result_status_enum.dart';
import '../enums/alignment_verdict_enum.dart';

class AlignmentResultEntity {
  final String principleId;
  final AlignmentResultStatusEnum status;
  final AlignmentVerdictEnum? verdict;
  final String summary;
  final List<String> evidence;
  final List<String> problems;
  final String suggestion;
  final DateTime? updatedAt;

  const AlignmentResultEntity({
    required this.principleId,
    required this.status,
    this.verdict,
    this.summary = '',
    this.evidence = const [],
    this.problems = const [],
    this.suggestion = '',
    this.updatedAt,
  });
}
