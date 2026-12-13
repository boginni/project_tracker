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
          for (final item in deviations.whereType<Map<String, dynamic>>())
            SyncDeviationEntity(
              title: item['title'] as String? ?? '',
              severity: switch (item['severity']) {
                'fine' => DeviationSeverityEnum.fine,
                'major' => DeviationSeverityEnum.major,
                _ => DeviationSeverityEnum.minor,
              },
              rule: item['rule'] as String? ?? '',
              description: item['description'] as String? ?? '',
              examples: _textList(item['examples']),
              isFixed: item['fixed'] == true,
            ),
      ],
      coverage: [
        if (coverage is List)
          for (final item in coverage.whereType<Map<String, dynamic>>())
            SyncCoverageEntity(
              section: item['section'] as String? ?? '',
              result: switch (item['result']) {
                'followed' => SyncCoverageResultEnum.followed,
                'deviates' => SyncCoverageResultEnum.deviates,
                'not_applicable' => SyncCoverageResultEnum.notApplicable,
                _ => SyncCoverageResultEnum.notChecked,
              },
              note: item['note'] as String? ?? '',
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

  static RefactorNeedEntity? _refactorNeed(Object? value) {
    if (value is! Map<String, dynamic> || value['needed'] == false) {
      return null;
    }

    return RefactorNeedEntity(
      summary: value['summary'] as String? ?? '',
      affectedFiles: (value['affectedFiles'] as num?)?.toInt() ?? 0,
      examples: _textList(value['examples']),
      suggestion: value['suggestion'] as String? ?? '',
    );
  }

  static List<String> _textList(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}
