import '../../../domain/dto/entities/refactor_need_entity.dart';
import '../../../domain/dto/entities/sync_coverage_entity.dart';
import '../../../domain/dto/entities/sync_deviation_entity.dart';
import '../../../domain/dto/entities/sync_report_entity.dart';
import '../../../domain/dto/enums/claude_md_suggestion_status_enum.dart';
import '../../../domain/dto/enums/deviation_severity_enum.dart';
import '../../../domain/dto/enums/sync_coverage_result_enum.dart';
import '../../../domain/dto/enums/fix_status_enum.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import '../../../domain/dto/enums/sync_report_status_enum.dart';
import '../../../domain/dto/enums/sync_verdict_enum.dart';

class SyncReportModel extends SyncReportEntity {
  const SyncReportModel({
    required super.project,
    required super.status,
    super.verdict,
    super.summary,
    super.deviations,
    super.coverage,
    super.claudeMdSummary,
    super.claudeMdStatus,
    super.refactor,
    super.refactorStatus,
    super.refactorSummary,
    super.updatedAt,
  });

  factory SyncReportModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackProject,
  }) {
    final deviations = json['deviations'];
    final coverage = json['coverage'];

    return SyncReportModel(
      project: json['project'] as String? ?? fallbackProject,
      status: switch (json['status']) {
        'requested' => SyncReportStatusEnum.requested,
        'done' => SyncReportStatusEnum.done,
        _ => SyncReportStatusEnum.failed,
      },
      verdict: switch (json['verdict']) {
        'in_line' => SyncVerdictEnum.inLine,
        'drifting' => SyncVerdictEnum.drifting,
        'out_of_line' => SyncVerdictEnum.outOfLine,
        _ => null,
      },
      summary: json['summary'] as String? ?? '',
      deviations: [
        if (deviations is List)
          for (final deviation in deviations.whereType<Map<String, dynamic>>())
            SyncDeviationEntity(
              title: deviation['title'] as String? ?? '',
              severity: switch (deviation['severity']) {
                'fine' => DeviationSeverityEnum.fine,
                'major' => DeviationSeverityEnum.major,
                _ => DeviationSeverityEnum.minor,
              },
              rule: deviation['rule'] as String? ?? '',
              description: deviation['description'] as String? ?? '',
              examples: _textList(deviation['examples']),
              isFixed: deviation['fixed'] == true,
            ),
      ],
      coverage: [
        if (coverage is List)
          for (final check in coverage.whereType<Map<String, dynamic>>())
            SyncCoverageEntity(
              section: check['section'] as String? ?? '',
              result: switch (check['result']) {
                'followed' => SyncCoverageResultEnum.followed,
                'deviates' => SyncCoverageResultEnum.deviates,
                'not_applicable' => SyncCoverageResultEnum.notApplicable,
                _ => SyncCoverageResultEnum.notChecked,
              },
              note: check['note'] as String? ?? '',
            ),
      ],
      claudeMdSummary: json['claudeMdSummary'] as String? ?? '',
      claudeMdStatus: switch (json['claudeMdStatus']) {
        'applied' => ClaudeMdSuggestionStatusEnum.applied,
        'discarded' => ClaudeMdSuggestionStatusEnum.discarded,
        _ => ClaudeMdSuggestionStatusEnum.pending,
      },
      refactor: _refactorNeed(json['refactor']),
      refactorStatus: switch (json['refactorStatus']) {
        'requested' => FixStatusEnum.requested,
        'done' => FixStatusEnum.done,
        'failed' => FixStatusEnum.failed,
        _ => null,
      },
      refactorSummary: json['refactorSummary'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static Map<String, dynamic> requestJson({
    required String project,
    required SyncModeEnum mode,
    required DateTime requestedAt,
  }) {
    return {
      'project': project,
      'mode': mode.name,
      'status': SyncReportStatusEnum.requested.name,
      'summary': '',
      'updatedAt': requestedAt.toIso8601String(),
    };
  }

  static RefactorNeedEntity? _refactorNeed(Object? refactor) {
    if (refactor is! Map<String, dynamic> || refactor['needed'] == false) {
      return null;
    }

    return RefactorNeedEntity(
      summary: refactor['summary'] as String? ?? '',
      affectedFiles: (refactor['affectedFiles'] as num?)?.toInt() ?? 0,
      examples: _textList(refactor['examples']),
      suggestion: refactor['suggestion'] as String? ?? '',
    );
  }

  static List<String> _textList(Object? field) =>
      field is List ? field.whereType<String>().toList() : const [];
}
