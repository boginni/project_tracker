import '../enums/claude_md_suggestion_status_enum.dart';
import '../enums/deviation_severity_enum.dart';
import '../enums/fix_status_enum.dart';
import '../enums/sync_report_status_enum.dart';
import '../enums/sync_verdict_enum.dart';
import 'refactor_need_entity.dart';
import 'sync_coverage_entity.dart';
import 'sync_deviation_entity.dart';

class SyncReportEntity {
  final String project;
  final SyncReportStatusEnum status;
  final SyncVerdictEnum? verdict;
  final String summary;
  final List<SyncDeviationEntity> deviations;
  final List<SyncCoverageEntity> coverage;
  final String claudeMdSummary;
  final ClaudeMdSuggestionStatusEnum claudeMdStatus;
  final RefactorNeedEntity? refactor;
  final FixStatusEnum? refactorStatus;
  final String refactorSummary;
  final DateTime? updatedAt;

  const SyncReportEntity({
    required this.project,
    required this.status,
    this.verdict,
    this.summary = '',
    this.deviations = const [],
    this.coverage = const [],
    this.claudeMdSummary = '',
    this.claudeMdStatus = ClaudeMdSuggestionStatusEnum.pending,
    this.refactor,
    this.refactorStatus,
    this.refactorSummary = '',
    this.updatedAt,
  });

  bool get needsRefactor =>
      refactor != null && refactorStatus != FixStatusEnum.done;

  int deviationsOf(DeviationSeverityEnum severity) =>
      deviations.where((deviation) => deviation.severity == severity).length;
}
