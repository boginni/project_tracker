import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_proposal_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/proposal_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/proposal_status_enum.dart';
import 'package:project_tracker/src/ui/proposal_detail/controllers/proposal_detail_controller.dart';

void main() {
  const proposal = HarnessProposalEntity(
    id: '0001-x',
    title: 'X',
    status: ProposalStatusEnum.applied,
    documentPath: '/t/proposals/0001-x/proposal.md',
    document: '',
  );
  const entry = ProposalProjectEntity(
    project: TrackedProjectEntity(name: 'violin_app', path: '/p/violin_app'),
    isInScope: true,
    fixFilePath: '/t/proposals/0001-x/fixes/violin_app.json',
  );

  test(
    'given harness mode when building the prompt then code is left alone and noted in docs',
    () {
      final prompt = ProposalDetailController.fixPrompt(
        proposal,
        entry,
        FixModeEnum.harness,
      );

      expect(prompt, contains('/t/proposals/0001-x/proposal.md'));
      expect(prompt, contains('Do not change code'));
      expect(prompt, contains(ProposalDetailController.pendingFixesFile));
      expect(prompt, contains('/t/proposals/0001-x/fixes/violin_app.json'));
      expect(prompt, contains('"mode": "harness"'));
    },
  );

  test('given refactor mode when building the prompt then it refactors', () {
    final prompt = ProposalDetailController.fixPrompt(
      proposal,
      entry,
      FixModeEnum.refactor,
    );

    expect(prompt, contains('refactor the code'));
    expect(prompt, isNot(contains('Do not change code')));
    expect(prompt, contains('"mode": "refactor"'));
  });
}
