import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/enums/deviation_severity_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/claude_md_suggestion_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_coverage_result_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_report_status_enum.dart';
import 'package:project_tracker/src/external/dto/models/sync_report_model.dart';

void main() {
  test(
    'given a half-written report when parsing then unknown values fall back leniently',
    () {
      final report = SyncReportModel.fromJson(
        {
          'status': 'weird',
          'verdict': 'maybe',
          'deviations': [
            {
              'title': 'A',
              'severity': 'odd',
              'examples': ['a.dart', 3],
            },
            'not a map',
          ],
          'refactor': {'needed': false},
        },
        fallbackProject: 'violin_app',
      );

      expect(report.project, 'violin_app');
      expect(report.status, SyncReportStatusEnum.failed);
      expect(report.verdict, isNull);
      expect(report.deviations.single.severity, DeviationSeverityEnum.minor);
      expect(report.deviations.single.examples, ['a.dart']);
      expect(report.refactor, isNull);
      expect(report.needsRefactor, isFalse);
    },
  );

  test(
    'given a finished refactor when parsing then the report no longer needs one',
    () {
      final report = SyncReportModel.fromJson({
        'status': 'done',
        'refactor': {'needed': true, 'summary': 's', 'affectedFiles': 4},
        'refactorStatus': 'done',
        'deviations': [
          {'title': 'A', 'severity': 'major'},
          {'title': 'B', 'severity': 'fine'},
        ],
      }, fallbackProject: 'x');

      expect(report.refactor?.affectedFiles, 4);
      expect(report.refactorStatus, FixStatusEnum.done);
      expect(report.needsRefactor, isFalse);
      expect(report.deviationsOf(DeviationSeverityEnum.major), 1);
      expect(report.deviationsOf(DeviationSeverityEnum.fine), 1);
    },
  );

  test(
    'given coverage and a CLAUDE.md summary when parsing then each section keeps its result',
    () {
      final report = SyncReportModel.fromJson({
        'status': 'done',
        'coverage': [
          {'section': 'Layer rules', 'result': 'followed'},
          {'section': 'Routing', 'result': 'not_applicable', 'note': 'no UI'},
          {'section': 'Tests', 'result': 'odd'},
          'not a map',
        ],
        'claudeMdSummary': 'Adds the store rule.',
        'claudeMdStatus': 'applied',
      }, fallbackProject: 'x');

      expect(report.coverage.map((item) => item.result), [
        SyncCoverageResultEnum.followed,
        SyncCoverageResultEnum.notApplicable,
        SyncCoverageResultEnum.notChecked,
      ]);
      expect(report.coverage[1].note, 'no UI');
      expect(report.claudeMdSummary, 'Adds the store rule.');
      expect(report.claudeMdStatus, ClaudeMdSuggestionStatusEnum.applied);
    },
  );
}
