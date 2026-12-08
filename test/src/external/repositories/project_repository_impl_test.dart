import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_rule_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_harness_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/rule_report_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/rule_report_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/add_project_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_group_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/rule_scope_kind_enum.dart';
import 'package:project_tracker/src/domain/dto/params/create_project_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/set_project_parent_params_entity.dart';
import 'package:project_tracker/src/external/datasources/background_runner.dart';
import 'package:project_tracker/src/external/datasources/claude_datasource.dart';
import 'package:project_tracker/src/external/datasources/flutter_datasource.dart';
import 'package:project_tracker/src/external/datasources/git_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_preview_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/template_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_repository_impl.dart';

class MockTrackerDatasource extends Mock implements TrackerDatasource {}

class MockHarnessDatasource extends Mock implements HarnessDatasource {}

class MockHarnessHistoryDatasource extends Mock
    implements HarnessHistoryDatasource {}

class MockTemplateDatasource extends Mock implements TemplateDatasource {}

class MockGitDatasource extends Mock implements GitDatasource {}

class MockClaudeDatasource extends Mock implements ClaudeDatasource {}

class MockFlutterDatasource extends Mock implements FlutterDatasource {}

class MockHarnessPreviewDatasource extends Mock
    implements HarnessPreviewDatasource {}

void main() {
  late MockTrackerDatasource tracker;
  late MockHarnessDatasource harness;
  late MockTemplateDatasource template;
  late MockHarnessHistoryDatasource history;
  late ProjectRepositoryImpl repository;

  const musicLib = TrackedProjectEntity(
    name: 'music_lib',
    path: '/p/music_lib',
  );
  const violin = TrackedProjectEntity(
    name: 'violin_app',
    path: '/p/violin_app',
  );

  const setup = HarnessSetupEntity(
    id: 'app_template',
    name: 'app_template',
    templateDirectory: '/p/app_template',
  );

  const music = ProjectGroupEntity(
    id: 'music',
    name: 'music',
    setupId: 'app_template',
    directory: '/t/groups/music',
  );

  const emptyHarness = ProjectHarnessEntity(
    folderExists: true,
    isGitRepository: true,
    files: [],
  );

  setUpAll(() => registerFallbackValue(<TrackedProjectEntity>[]));

  setUp(() {
    tracker = MockTrackerDatasource();
    harness = MockHarnessDatasource();
    template = MockTemplateDatasource();
    history = MockHarnessHistoryDatasource();
    final git = MockGitDatasource();
    final claude = MockClaudeDatasource();
    final flutter = MockFlutterDatasource();
    final preview = MockHarnessPreviewDatasource();
    repository = ProjectRepositoryImpl(
      tracker,
      harness,
      template,
      history,
      git,
      claude,
      flutter,
      preview,
      const _InlineRunner(),
    );
    when(() => git.workingTree(any())).thenAnswer((_) async => null);
    when(claude.liveSessions).thenAnswer((_) async => []);
    when(() => flutter.isFlutterProject(any())).thenReturn(false);
    when(() => preview.status(any())).thenAnswer((_) async => null);
    when(() => history.head()).thenAnswer((_) async => 'head');
    when(() => history.versionsSince(any(), any())).thenAnswer((_) async => 0);

    when(() => tracker.getSetups()).thenAnswer((_) async => [setup]);
    when(() => tracker.getGroups()).thenAnswer((_) async => [music]);
    when(() => harness.modifiedAt(any())).thenReturn(null);

    when(
      () => tracker.getProjects(),
    ).thenAnswer((_) async => [musicLib, violin]);
    when(() => harness.getHarness(any())).thenAnswer((_) async => emptyHarness);
    when(() => tracker.saveProjects(any())).thenAnswer((_) async {});
  });

  test(
    'given two rules and one report when loading overviews then pending counts differ',
    () async {
      when(() => tracker.getRules()).thenAnswer(
        (_) async => const [
          HarnessRuleEntity(
            id: 'a',
            title: 'A',
            statement: '',
            interpretation: '',
          ),
          HarnessRuleEntity(
            id: 'b',
            title: 'B',
            statement: '',
            interpretation: '',
          ),
        ],
      );
      when(() => tracker.getReports('a')).thenAnswer(
        (_) async => const [
          RuleReportEntity(
            ruleId: 'a',
            projectName: 'music_lib',
            status: RuleReportStatusEnum.applied,
            summary: '',
            changes: [],
          ),
        ],
      );
      when(() => tracker.getReports('b')).thenAnswer((_) async => []);

      final result = await repository.getProjectOverviews();

      expect(result.isSuccess, isTrue);
      expect(result.success.map((overview) => overview.pendingRules), [1, 2]);
    },
  );

  test(
    'given a missing folder when adding then it fails with folder not found',
    () async {
      when(() => harness.resolveProjectFolder(any())).thenReturn(null);

      final result = await repository.addProject(
        const AddProjectParamsEntity(path: '/nope'),
      );

      expect(result.failure, isA<ProjectFolderNotFoundFailure>());
      verifyNever(() => tracker.saveProjects(any()));
    },
  );

  test(
    'given a tracked name when adding then it fails with already tracked',
    () async {
      when(
        () => harness.resolveProjectFolder(any()),
      ).thenReturn('/other/music_lib');
      when(() => harness.projectName(any())).thenReturn('music_lib');

      final result = await repository.addProject(
        const AddProjectParamsEntity(path: '/other/music_lib'),
      );

      expect(result.failure, isA<ProjectAlreadyTrackedFailure>());
    },
  );

  test(
    'given a new folder when adding then it is saved after the others',
    () async {
      when(() => harness.resolveProjectFolder(any())).thenReturn('/p/gamerpg');
      when(() => harness.projectName(any())).thenReturn('gamerpg');

      final result = await repository.addProject(
        const AddProjectParamsEntity(path: '/p/gamerpg'),
      );

      expect(result.success.name, 'gamerpg');
      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;
      expect(saved.map((project) => project.name), [
        'music_lib',
        'violin_app',
        'gamerpg',
      ]);
    },
  );

  test(
    'given an unknown name when loading detail then it fails with not found',
    () async {
      final result = await repository.getProjectDetail('ghost');

      expect(result.failure, isA<ProjectNotFoundFailure>());
    },
  );

  test(
    'given a tracked project when removing then the others are kept',
    () async {
      await repository.removeProject('music_lib');

      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;
      expect(saved.map((project) => project.name), ['violin_app']);
    },
  );

  test(
    'given a group when creating a project then it is copied from the group setup with its layer',
    () async {
      when(() => tracker.getRules()).thenAnswer((_) async => []);
      when(
        () => template.createFromTemplate(
          templateDirectory: any(named: 'templateDirectory'),
          name: any(named: 'name'),
          extraClaudeMdPath: any(named: 'extraClaudeMdPath'),
        ),
      ).thenAnswer((_) async => '/p/new_violin');

      final result = await repository.createProject(
        const CreateProjectParamsEntity(name: 'new_violin', groupId: 'music'),
      );

      verify(
        () => template.createFromTemplate(
          templateDirectory: '/p/app_template',
          name: 'new_violin',
          extraClaudeMdPath: '/t/groups/music/CLAUDE.md',
        ),
      ).called(1);
      expect(result.success.groupId, 'music');
      expect(result.success.setupId, isNull);
      expect(result.success.harnessVersion, 'head');
    },
  );

  test('given an invalid name when creating then nothing is copied', () async {
    final result = await repository.createProject(
      const CreateProjectParamsEntity(name: 'My App', setupId: 'app_template'),
    );

    expect(result.failure, isA<InvalidProjectNameFailure>());
    verifyNever(
      () => template.createFromTemplate(
        templateDirectory: any(named: 'templateDirectory'),
        name: any(named: 'name'),
        extraClaudeMdPath: any(named: 'extraClaudeMdPath'),
      ),
    );
  });

  test(
    'given a group rule when loading overviews then only group members owe it',
    () async {
      when(() => tracker.getProjects()).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(
            name: 'violin_app',
            path: '/p/v',
            groupId: 'music',
          ),
          TrackedProjectEntity(
            name: 'gamerpg',
            path: '/p/g',
            setupId: 'app_template',
          ),
        ],
      );
      when(() => tracker.getRules()).thenAnswer(
        (_) async => const [
          HarnessRuleEntity(
            id: 'a',
            title: 'A',
            statement: '',
            interpretation: '',
            scopeKind: RuleScopeKindEnum.group,
            scopeId: 'music',
          ),
        ],
      );
      when(() => tracker.getReports('a')).thenAnswer((_) async => []);

      final result = await repository.getProjectOverviews();

      expect(result.success.map((o) => o.pendingRules), [1, 0]);
      expect(result.success.first.lineage.group?.id, 'music');
      expect(result.success.first.lineage.setup?.id, 'app_template');
      expect(result.success.first.lineage.isOutdated, isTrue);
    },
  );

  test(
    'given a new parent when setting it then the sync time is cleared',
    () async {
      await repository.setProjectParent(
        const SetProjectParentParamsEntity(
          projectName: 'music_lib',
          groupId: 'music',
        ),
      );

      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;
      expect(saved.first.groupId, 'music');
      expect(saved.first.harnessVersion, isNull);
    },
  );
}

class _InlineRunner implements BackgroundRunner {
  const _InlineRunner();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
