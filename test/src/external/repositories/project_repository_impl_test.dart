import 'dart:async';
import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_harness_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/params/add_project_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_group_entity.dart';
import 'package:project_tracker/src/domain/dto/params/create_project_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/set_project_parent_params_entity.dart';
import 'package:project_tracker/src/external/datasources/git_remote_datasource.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/flutter_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_comparison_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_preview_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_tree_datasource.dart';
import 'package:project_tracker/src/external/datasources/template_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_icon_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_overview_datasource.dart';
import 'package:project_tracker/src/external/datasources/pubspec_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_repository_impl.dart';

class MockTrackerDatasource extends Mock implements TrackerDatasource {}

class MockHarnessDatasource extends Mock implements HarnessDatasource {}

class MockHarnessHistoryDatasource extends Mock
    implements HarnessHistoryDatasource {}

class MockTemplateDatasource extends Mock implements TemplateDatasource {}

class MockGitDatasource extends Mock implements GitDatasource {}

class MockAgentSessions extends Mock implements AgentSessionsRepository {}

class MockAgentChat extends Mock implements AgentChatRepository {}

class MockAgentCommand extends Mock implements AgentCommandRepository {}

class MockAgentRuns extends Mock implements AgentRunsRepository {}

class MockFlutterDatasource extends Mock implements FlutterDatasource {}

class MockProjectIconDatasource extends Mock implements ProjectIconDatasource {}

class MockHarnessPreviewDatasource extends Mock
    implements HarnessPreviewDatasource {}

void main() {
  late MockTrackerDatasource tracker;
  late MockHarnessDatasource harness;
  late MockTemplateDatasource template;
  late MockHarnessHistoryDatasource history;
  late ProjectRepositoryImpl repository;
  late MockProjectIconDatasource icons;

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
    final claude = MockAgentSessions();
    final flutter = MockFlutterDatasource();
    final preview = MockHarnessPreviewDatasource();
    icons = MockProjectIconDatasource();
    repository = ProjectRepositoryImpl(
      tracker,
      harness,
      template,
      history,
      AgentAdapter(
        provider: const AgentProviderEntity(
          id: 'claude',
          name: 'Claude Code',
          defaultModel: 'm',
        ),
        chat: MockAgentChat(),
        command: MockAgentCommand(),
        runs: MockAgentRuns(),
        sessions: claude,
      ),
      HarnessTreeDatasource(
        tracker,
        harness,
        history,
      ),
      ProjectOverviewDatasource(
        tracker,
        harness,
        git,
        flutter,
        preview,
        icons,
        HarnessTreeDatasource(
          tracker,
          harness,
          history,
        ),
        HarnessComparisonDatasource(
          git,
        ),
        const PubspecDatasource(),
        const GitRemoteDatasource(),
        const _InlineIsolateDatasource(),
      ),
    );
    when(() => git.workingTree(any())).thenAnswer((_) async => null);
    when(
      claude.liveSessions,
    ).thenAnswer((_) async => const Result.success([]));
    when(() => flutter.isFlutterProject(any())).thenAnswer((_) async => false);
    when(() => preview.status(any())).thenAnswer((_) async => null);
    when(() => icons.iconCandidates(any())).thenAnswer((_) async => []);
    when(() => history.head()).thenAnswer((_) async => 'head');
    when(() => history.versionsSince(any(), any())).thenAnswer((_) async => 0);

    when(() => tracker.getSetups()).thenAnswer((_) async => [setup]);
    when(() => tracker.getGroups()).thenAnswer((_) async => [music]);
    when(() => harness.modifiedAt(any())).thenAnswer((_) async => null);

    when(
      () => tracker.getProjects(),
    ).thenAnswer((_) async => [musicLib, violin]);
    when(() => harness.getHarness(any())).thenAnswer((_) async => emptyHarness);
    when(() => tracker.saveProjects(any())).thenAnswer((_) async {});
  });

  test(
    'given a stock icon shared with another project and a real one on the next platform when loading overviews then the real one is shown',
    () async {
      const linuxIcon = 'linux/runner/resources/app_icon.png';
      const androidIcon =
          'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png';
      final stock = Uint8List.fromList([1, 2]);
      when(
        () => icons.iconCandidates(musicLib.path),
      ).thenAnswer((_) async => [linuxIcon, androidIcon]);
      when(
        () => icons.iconCandidates(violin.path),
      ).thenAnswer((_) async => [linuxIcon]);
      when(() => icons.iconSize(any(), any())).thenAnswer((_) async => null);
      when(() => icons.iconSize(any(), linuxIcon)).thenAnswer((_) async => 2);
      when(
        () => icons.readIcon(any(), linuxIcon),
      ).thenAnswer((_) async => stock);
      when(
        () => icons.iconSize(musicLib.path, androidIcon),
      ).thenAnswer((_) async => 1);
      when(
        () => icons.readIcon(musicLib.path, androidIcon),
      ).thenAnswer((_) async => Uint8List.fromList([9]));

      final result = await repository.getProjectOverviews();

      final byName = {
        for (final overview in result.success)
          overview.project.name: overview.icon,
      };
      expect(byName['music_lib'], [9]);
      expect(byName['violin_app'], isNull);
    },
  );

  test(
    'given a missing folder when adding then it fails with folder not found',
    () async {
      when(
        () => harness.resolveProjectFolder(any()),
      ).thenAnswer((_) async => null);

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
      ).thenAnswer((_) async => '/other/music_lib');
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
      when(
        () => harness.resolveProjectFolder(any()),
      ).thenAnswer((_) async => '/p/gamerpg');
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
    'given a group member when loading overviews then its lineage follows the group',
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
      final result = await repository.getProjectOverviews();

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

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
