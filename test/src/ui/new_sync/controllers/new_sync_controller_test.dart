import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_agent_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_candidate_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_detail_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_run_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_target_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_target_kind_enum.dart';
import 'package:project_tracker/src/domain/dto/params/start_sync_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/sync_repository.dart';
import 'package:project_tracker/src/ui/new_sync/controllers/new_sync_controller.dart';
import 'package:project_tracker/src/ui/new_sync/controllers/new_sync_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockSyncRepository extends Mock implements SyncRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

SyncCandidateEntity _candidate(String name, {String? group, int lines = 0}) =>
    SyncCandidateEntity(
      project: TrackedProjectEntity(
        name: name,
        path: '/p/$name',
        groupId: group,
      ),
      groupId: group,
      sourceLines: lines,
    );

SyncProjectEntity _entry(String name) => SyncProjectEntity(
  project: TrackedProjectEntity(name: name, path: '/p/$name'),
  reportFilePath: '/t/syncs/0001-audit-x/reports/$name.json',
);

SyncDetailEntity _plan(SyncModeEnum mode) => SyncDetailEntity(
  sync: SyncRunEntity(id: '0001-${mode.name}-x', mode: mode, targets: const []),
  projects: const [],
  procedurePath: '/t/syncs/PROCEDURE.md',
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const StartSyncParamsEntity(mode: SyncModeEnum.audit, targets: []),
    );
  });

  final candidates = [
    _candidate('violin_app', group: 'music', lines: 10000),
    _candidate('music_lib', group: 'music', lines: 2500),
    _candidate('vaibe_piano', group: 'music'),
    _candidate('gamerpg', lines: 5000),
  ];

  test(
    'given a group run as one agent when building targets then its selected members share one target',
    () {
      final targets = NewSyncController.targetsOf(
        candidates,
        selection: {'violin_app', 'music_lib', 'gamerpg'},
        groupsAsOne: {'music'},
      );

      expect(targets.map((t) => (t.kind, t.id)), [
        (SyncTargetKindEnum.group, 'music'),
        (SyncTargetKindEnum.project, 'gamerpg'),
      ]);
      expect(targets.first.projects, ['violin_app', 'music_lib']);
    },
  );

  test(
    'given a group not run as one when building targets then each member is its own target',
    () {
      final targets = NewSyncController.targetsOf(
        candidates,
        selection: {'violin_app', 'music_lib'},
        groupsAsOne: {},
      );

      expect(
        targets.map((t) => t.kind),
        everyElement(SyncTargetKindEnum.project),
      );
      expect(targets, hasLength(2));
    },
  );

  test(
    'given a group target when estimating then its members add up and fixing costs more',
    () {
      const target = SyncTargetEntity(
        kind: SyncTargetKindEnum.group,
        id: 'music',
        projects: ['violin_app', 'music_lib'],
      );

      final audit = NewSyncController.estimateMinutes(
        target,
        candidates,
        SyncModeEnum.audit,
      );
      final harness = NewSyncController.estimateMinutes(
        target,
        candidates,
        SyncModeEnum.refactor,
      );

      expect(audit, (4 + 4) + (4 + 1));
      expect(harness, (4 + 4) * 2 + 4 + (4 + 1) * 2 + 4);
    },
  );

  test(
    'given a group partly selected when toggling the group then every member is selected, and again none',
    () async {
      final repository = _MockSyncRepository();
      when(() => repository.planSync(any())).thenAnswer(
        (_) async => Result.success(_plan(SyncModeEnum.audit)),
      );
      final store = NewSyncStore()
        ..state = NewSyncStoreState.success(candidates)
        ..selection = {'violin_app'};
      final controller = NewSyncController(
        repository,
        _MockDesktopRepository(),
        store: store,
        terminalController: _MockTerminalController(),
      );

      await controller.toggleGroup('music');
      expect(store.selection, {'violin_app', 'music_lib', 'vaibe_piano'});
      expect(store.plan, isNotNull);

      await controller.toggleGroup('music');
      expect(store.selection, isEmpty);
      expect(store.plan, isNull);
    },
  );

  test(
    'given a plan answered after the selection changed when updating the plan then the stale plan is dropped',
    () async {
      final repository = _MockSyncRepository();
      final store = NewSyncStore()
        ..state = NewSyncStoreState.success(candidates)
        ..selection = {'gamerpg'};
      when(() => repository.planSync(any())).thenAnswer((_) async {
        store.selection = {'music_lib'};
        return Result.success(_plan(SyncModeEnum.audit));
      });

      await NewSyncController(
        repository,
        _MockDesktopRepository(),
        store: store,
        terminalController: _MockTerminalController(),
      ).updatePlan();

      expect(store.plan, isNull);
    },
  );

  test(
    'given a selection when starting then one agent opens per target, the group one in its folder with members attached',
    () async {
      final repository = _MockSyncRepository();
      final terminal = _MockTerminalController();
      final store = NewSyncStore()
        ..state = NewSyncStoreState.success(candidates)
        ..selection = {'violin_app', 'music_lib', 'gamerpg'}
        ..groupsAsOne = {'music'};
      registerFallbackValue(
        const StartSyncParamsEntity(mode: SyncModeEnum.audit, targets: []),
      );
      when(() => repository.startSync(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.single as StartSyncParamsEntity;

        return Result.success(
          SyncDetailEntity(
            sync: SyncRunEntity(
              id: '0001-audit-x',
              mode: params.mode,
              targets: params.targets,
            ),
            projects: [
              _entry('violin_app'),
              _entry('music_lib'),
              _entry('gamerpg'),
            ],
            procedurePath: '/t/syncs/PROCEDURE.md',
            agents: [
              for (final target in params.targets)
                SyncAgentEntity(
                  target: target,
                  workingDirectory: target.kind == SyncTargetKindEnum.group
                      ? '/t/groups/${target.id}'
                      : '/p/${target.id}',
                  addDirectories: target.kind == SyncTargetKindEnum.group
                      ? [for (final name in target.projects) '/p/$name']
                      : const [],
                  prompt: 'prompt for ${target.id}',
                ),
            ],
          ),
        );
      });
      when(
        () => terminal.openClaude(
          title: any(named: 'title'),
          workingDirectory: any(named: 'workingDirectory'),
          addDirectories: any(named: 'addDirectories'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) async {});

      await NewSyncController(
        repository,
        _MockDesktopRepository(),
        store: store,
        terminalController: terminal,
      ).start(title: 'Sync');

      final calls = verify(
        () => terminal.openClaude(
          title: any(named: 'title'),
          workingDirectory: captureAny(named: 'workingDirectory'),
          addDirectories: captureAny(named: 'addDirectories'),
          prompt: captureAny(named: 'prompt'),
        ),
      ).captured;
      expect(calls, [
        ['/p/violin_app', '/p/music_lib'],
        '/t/groups/music',
        'prompt for music',
        <String>[],
        '/p/gamerpg',
        'prompt for gamerpg',
      ]);
      expect(store.startedSyncId, '0001-audit-x');
      expect(store.isStarting, isFalse);
    },
  );
}
