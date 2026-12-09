import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_proposal_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/proposal_detail_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/proposal_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/proposal_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/save_proposal_document_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/proposal_repository.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/ui/proposal_detail/controllers/proposal_detail_controller.dart';
import 'package:project_tracker/src/ui/proposal_detail/controllers/proposal_detail_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockProposalRepository extends Mock implements ProposalRepository {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

ProposalDetailEntity _detail(
  String document, {
  ProposalStatusEnum status = ProposalStatusEnum.draft,
}) => ProposalDetailEntity(
  proposal: HarnessProposalEntity(
    id: '0003-x',
    title: 'X',
    status: status,
    documentPath: '/t/proposals/0003-x/proposal.md',
    document: document,
  ),
  projects: const [],
  templatePath: '/t/proposals/TEMPLATE.md',
);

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

  group('editing', () {
    late _MockProposalRepository repository;
    late _MockTerminalController terminalController;
    late ProposalDetailStore store;
    late ProposalDetailController controller;

    setUpAll(() {
      registerFallbackValue(
        const SaveProposalDocumentParamsEntity(id: '', document: ''),
      );
    });

    setUp(() {
      repository = _MockProposalRepository();
      terminalController = _MockTerminalController();
      store = ProposalDetailStore();
      final watch = _MockTrackerWatchRepository();
      when(watch.watchChanges).thenAnswer((_) => const Stream.empty());
      when(
        () => terminalController.openChat(
          title: any(named: 'title'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) async {});
      controller = ProposalDetailController(
        repository,
        _MockDesktopRepository(),
        watch,
        id: '0003-x',
        store: store,
        terminalController: terminalController,
      );
    });

    test(
      'given a draft when initialising then it opens in the editor with its text',
      () async {
        when(
          () => repository.getProposalDetail('0003-x'),
        ).thenAnswer((_) async => Result.success(_detail('# X\n')));

        await controller.init();

        expect(store.isEditing, isTrue);
        expect(store.documentController.text, '# X\n');
      },
    );

    test(
      'given unsaved edits when the file changes on disk then the edits are kept',
      () async {
        var document = '# X\n';
        when(
          () => repository.getProposalDetail('0003-x'),
        ).thenAnswer((_) async => Result.success(_detail(document)));
        await controller.init();

        store.documentController.text = '# X\n\nmine';
        document = '# X\n\nfrom Claude';
        await controller.refresh();

        expect(store.documentController.text, '# X\n\nmine');
        expect(store.loadedDocument, '# X\n\nfrom Claude');
      },
    );

    test(
      'given no edits when the file changes on disk then the editor follows it',
      () async {
        var document = '# X\n';
        when(
          () => repository.getProposalDetail('0003-x'),
        ).thenAnswer((_) async => Result.success(_detail(document)));
        await controller.init();

        document = '# X\n\nfrom Claude';
        await controller.refresh();

        expect(store.documentController.text, '# X\n\nfrom Claude');
      },
    );

    test(
      'given unsaved edits when refining with Claude then they are saved before the chat opens',
      () async {
        var document = '# X\n';
        when(
          () => repository.getProposalDetail('0003-x'),
        ).thenAnswer((_) async => Result.success(_detail(document)));
        when(() => repository.saveDocument(any())).thenAnswer((
          invocation,
        ) async {
          final params =
              invocation.positionalArguments.single
                  as SaveProposalDocumentParamsEntity;
          document = params.document;
          return Result.success(_detail(document).proposal);
        });
        await controller.init();

        store.documentController.text = '# X\n\nidea';
        await controller.refineWithClaude(title: 'Claude');

        verify(() => repository.saveDocument(any())).called(1);
        final prompt =
            verify(
                  () => terminalController.openChat(
                    title: any(named: 'title'),
                    prompt: captureAny(named: 'prompt'),
                  ),
                ).captured.single
                as String;
        expect(prompt, contains('/t/proposals/0003-x/proposal.md'));
        expect(prompt, contains('/t/proposals/TEMPLATE.md'));
        expect(prompt, contains('leave its status as draft'));
      },
    );
  });
}
