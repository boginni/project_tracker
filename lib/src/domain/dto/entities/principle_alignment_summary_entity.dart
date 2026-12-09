import '../enums/alignment_verdict_enum.dart';

class PrincipleAlignmentSummaryEntity {
  final String runId;
  final DateTime? createdAt;
  final Map<String, AlignmentVerdictEnum> verdicts;
  final int checked;

  const PrincipleAlignmentSummaryEntity({
    required this.runId,
    required this.createdAt,
    required this.verdicts,
    required this.checked,
  });

  int countOf(AlignmentVerdictEnum verdict) =>
      verdicts.values.where((value) => value == verdict).length;

  @override
  bool operator ==(Object other) =>
      other is PrincipleAlignmentSummaryEntity &&
      other.runId == runId &&
      other.createdAt == createdAt &&
      other.checked == checked &&
      other.verdicts.length == verdicts.length &&
      verdicts.entries.every(
        (entry) => other.verdicts[entry.key] == entry.value,
      );

  @override
  int get hashCode => Object.hash(runId, createdAt, checked, verdicts.length);
}
