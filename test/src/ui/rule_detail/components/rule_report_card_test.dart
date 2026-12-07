import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_change_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/refactor_need_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/rule_report_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/rule_report_status_enum.dart';
import 'package:project_tracker/src/ui/rule_detail/components/rule_report_card.dart';

import '../../../../material_app_testing.dart';

void main() {
  testWidgets(
    'given a report needing refactor when shown then changes and refactor appear',
    (tester) async {
      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) => const RuleReportCard(
            report: RuleReportEntity(
              ruleId: '0001-enum-suffix',
              projectName: 'music_lib',
              status: RuleReportStatusEnum.applied,
              summary: 'Added the convention to Code style.',
              changes: [
                HarnessChangeEntity(
                  file: 'CLAUDE.md',
                  description: 'new naming line',
                ),
              ],
              refactor: RefactorNeedEntity(
                summary: '4 enums live in files without the suffix.',
                affectedFiles: 4,
                examples: ['lib/src/domain/instrument.dart'],
                suggestion: 'Rename and fix imports.',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('music_lib'), findsOneWidget);
      expect(find.text('Applied'), findsOneWidget);
      expect(find.text('Needs refactor · 4 files affected'), findsOneWidget);
      expect(find.text('lib/src/domain/instrument.dart'), findsOneWidget);
    },
  );
}
