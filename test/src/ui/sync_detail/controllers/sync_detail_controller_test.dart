import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/refactor_need_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_detail_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_report_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_run_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_report_status_enum.dart';
import 'package:project_tracker/src/domain/dto/entities/claude_md_suggestion_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/claude_md_suggestion_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/request_sync_refactors_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/sync_project_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/sync_repository.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/ui/sync_detail/controllers/sync_detail_controller.dart';
import 'package:project_tracker/src/ui/sync_detail/controllers/sync_detail_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockSyncRepository extends Mock implements SyncRepository {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

SyncProjectEntity _entry(
  String name, {
  bool refactor = false,
  FixStatusEnum? status,
}) => SyncProjectEntity(
  project: TrackedProjectEntity(name: name, path: '/p/$name'),
  reportFilePath: '/t/syncs/0001-x/reports/$name.json',
  report: SyncReportEntity(
    project: name,
    status: SyncReportStatusEnum.done,
    refactor: refactor
        ? const RefactorNeedEntity(
            summary: 's',
            affectedFiles: 2,
            examples: [],
            suggestion: 'do it',
          )
        : null,
    refactorStatus: status,
  ),
);

SyncDetailEntity _detail(List<SyncProjectEntity> projects) => SyncDetailEntity(
  sync: const SyncRunEntity(
    id: '0001-x',
    mode: SyncModeEnum.audit,
    targets: [],
  ),
  projects: projects,
  procedurePath: '/t/syncs/PROCEDURE.md',
);

void main() {
  late _MockSyncRepository repository;
  late _MockTerminalController terminal;
  late SyncDetailStore store;
  late SyncDetailController controller;

  setUpAll(() {
    registerFallbackValue(
      const RequestSyncRefactorsParamsEntity(syncId: '', projects: []),
    );
    registerFallbackValue(
      const SyncProjectParamsEntity(syncId: '', project: ''),
    );
  });

  setUp(() {
    repository = _MockSyncRepository();
    terminal = _MockTerminalController();
    store = SyncDetailStore();
    when(
      () => terminal.openClaude(
        title: any(named: 'title'),
        workingDirectory: any(named: 'workingDirectory'),
        prompt: any(named: 'prompt'),
      ),
    ).thenAnswer((_) async {});
    controller = SyncDetailController(
      repository,
      _MockTrackerWatchRepository(),
      _MockDesktopRepository(),
      id: '0001-x',
      store: store,
      terminalController: terminal,
    );
  });

  test(
    'given finished and pending refactors when toggling all then only pending ones are selected',
    () {
      store.state = SyncDetailStoreState.success(
        _detail([
          _entry('a', refactor: true),
          _entry('b', refactor: true, status: FixStatusEnum.done),
          _entry('c'),
        ]),
      );

      controller.toggleAllRefactors();

      expect(store.refactorSelection, {'a'});
    },
  );

  test(
    'given a selection when starting refactors then they are requested and one agent opens per project',
    () async {
      final detail = _detail([
        _entry('a', refactor: true),
        _entry('b', refactor: true),
      ]);
      when(
        () => repository.requestRefactors(any()),
      ).thenAnswer((_) async => Result.success(detail));
      store
        ..state = SyncDetailStoreState.success(detail)
        ..refactorSelection = {'b'};

      await controller.startRefactors(title: 'Refactor');

      final params =
          verify(
                () => repository.requestRefactors(captureAny()),
              ).captured.single
              as RequestSyncRefactorsParamsEntity;
      expect(params.projects, ['b']);
      final directories = verify(
        () => terminal.openClaude(
          title: any(named: 'title'),
          workingDirectory: captureAny(named: 'workingDirectory'),
          prompt: any(named: 'prompt'),
        ),
      ).captured;
      expect(directories, ['/p/b']);
      expect(store.refactorSelection, isEmpty);
    },
  );

  test(
    'given a report when building the refactor prompt then it names the report and spares fine deviations',
    () {
      final prompt = SyncDetailController.refactorPrompt(
        _detail([]),
        _entry('a', refactor: true),
      );

      expect(prompt, contains('/t/syncs/0001-x/reports/a.json'));
      expect(prompt, contains('leave the ones marked "fine"'));
      expect(prompt, contains('"refactorStatus"'));
      expect(prompt, contains('Never commit'));
      expect(prompt, contains('never stop to ask'));
    },
  );

  test(
    'given a suggested CLAUDE.md when applying it then the repository applies it and the page shows the result',
    () async {
      SyncProjectEntity withSuggestion(ClaudeMdSuggestionStatusEnum status) =>
          SyncProjectEntity(
            project: const TrackedProjectEntity(name: 'a', path: '/p/a'),
            reportFilePath: '/t/syncs/0001-x/reports/a.json',
            claudeMdSuggestion: ClaudeMdSuggestionEntity(
              current: '# Old',
              suggested: '# New',
              summary: '',
              status: status,
            ),
          );
      when(() => repository.applyClaudeMdSuggestion(any())).thenAnswer(
        (_) async => Result.success(
          _detail([withSuggestion(ClaudeMdSuggestionStatusEnum.applied)]),
        ),
      );

      await controller.applyClaudeMd('a');

      final params =
          verify(
                () => repository.applyClaudeMdSuggestion(captureAny()),
              ).captured.single
              as SyncProjectParamsEntity;
      expect(params.syncId, '0001-x');
      expect(params.project, 'a');
      final state = store.state as SyncDetailStoreSuccessState;
      expect(
        state.detail.projects.single.claudeMdSuggestion?.status,
        ClaudeMdSuggestionStatusEnum.applied,
      );
      expect(store.claudeMdDiffControllers.keys, ['a']);
    },
  );
}
