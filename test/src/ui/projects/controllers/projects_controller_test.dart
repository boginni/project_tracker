import 'package:feature_settings/feature_settings.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_store.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_controller.dart';
import 'package:project_tracker/src/domain/repositories/secrets_repository.dart';
import 'package:project_tracker/src/domain/repositories/account_project_repository.dart';
import 'package:project_tracker/src/ui/account_projects/controllers/account_projects_controller.dart';
import 'package:project_tracker/src/ui/account_projects/controllers/account_projects_store.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/domain/dto/entities/clone_progress_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_harness_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_overview_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/harness_layer_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_run_repository.dart';
import 'package:project_tracker/src/ui/broadcast/controllers/broadcast_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/add_project_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/new_project_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/project_creation_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockLayerRepository extends Mock implements HarnessLayerRepository {}

class _MockGitRepository extends Mock implements GitOperationsRepository {}

class _MockRunRepository extends Mock implements ProjectRunRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

class _MockBroadcastController extends Mock implements BroadcastController {}

class _MockAccountProjectRepository extends Mock
    implements AccountProjectRepository {}

class _MockSecretsRepository extends Mock implements SecretsRepository {}

void main() {
  late _MockProjectRepository repository;
  late _MockGitRepository gitRepository;
  late _MockAccountProjectRepository accountRepository;
  late ProjectsStore store;
  late PushReviewStore pushReviewStore;
  late ProjectsController controller;
  late Settings settings;

  setUp(() {
    settings = Settings(
      InMemorySettingsDatasource(),
      plugins: const [ProjectTrackerSettings()],
    );
    repository = _MockProjectRepository();
    gitRepository = _MockGitRepository();
    accountRepository = _MockAccountProjectRepository();
    store = ProjectsStore();
    pushReviewStore = PushReviewStore();
    controller = ProjectsController(
      repository,
      gitRepository,
      _MockRunRepository(),
      settings,
      accountRepository,
      store: store,
      creationController: ProjectCreationController(
        repository,
        _MockLayerRepository(),
        _MockDesktopRepository(),
        addProjectStore: AddProjectStore(),
        newProjectStore: NewProjectStore(),
      ),
      quickCommitController: QuickCommitController(
        gitRepository,
        store: QuickCommitStore(),
      ),
      commitReviewController: CommitReviewController(
        gitRepository,
        store: CommitReviewStore(),
      ),
      pushReviewController: PushReviewController(
        gitRepository,
        store: pushReviewStore,
      ),
      terminalController: _MockTerminalController(),
      secretsController: SecretsController(
        _MockSecretsRepository(),
        settings,
        store: SecretsStore(),
      ),
      broadcastController: _MockBroadcastController(),
      accountProjectsController: AccountProjectsController(
        _MockAccountProjectRepository(),
        store: AccountProjectsStore(),
      ),
    );
    when(
      repository.getProjectOverviews,
    ).thenAnswer((_) async => const Result.success([]));
  });

  test(
    'given a locked project when selecting it or its group then it stays out of the selection',
    () {
      controller.onLockedProjects(['smartpad']);

      controller.toggleSelection('smartpad');
      expect(store.selection, isEmpty);

      controller.toggleGroupSelection(['smartpad', 'vaibe_piano']);
      expect(store.selection, {'vaibe_piano'});
    },
  );

  test(
    'given a selected project when it gets locked then it leaves the selection',
    () {
      controller
        ..toggleSelection('smartpad')
        ..toggleSelection('vaibe_piano')
        ..onLockedProjects(['smartpad']);

      expect(store.selection, {'vaibe_piano'});
    },
  );

  test(
    'given part of a group selected when toggling the group then all of it is selected, and toggling again clears it',
    () {
      controller.toggleSelection('violin_app');

      controller.toggleGroupSelection(['violin_app', 'vaibe_piano']);
      expect(store.selection, {'violin_app', 'vaibe_piano'});

      controller.toggleGroupSelection(['violin_app', 'vaibe_piano']);
      expect(store.selection, isEmpty);
    },
  );

  test(
    'given a project opened before when opening it again then its detail route is reused',
    () {
      controller.selectProject('violin_app');
      final route = store.detailRoutes['violin_app'];
      controller
        ..selectProject('music_lib')
        ..selectProject('violin_app');

      expect(store.currentProject, 'violin_app');
      expect(store.detailRoutes['violin_app'], same(route));
    },
  );

  test(
    'given a project shown when a group is opened then the side panel shows the group, and a project replaces it again',
    () {
      controller
        ..selectProject('violin_app')
        ..selectGroup('music');

      expect(store.currentProject, isNull);
      expect(store.currentDetailKey, ProjectsStore.groupDetailKeyOf('music'));
      expect(store.detailRoutes[store.currentDetailKey], isNotNull);

      controller.selectProject('violin_app');

      expect(store.currentGroup, isNull);
      expect(store.currentDetailKey, 'violin_app');
    },
  );

  test(
    'given an expanded section when it is toggled twice then it collapses and expands again',
    () {
      controller.toggleSection('music');
      expect(store.collapsedSections, {'music'});

      controller.toggleSection('music');
      expect(store.collapsedSections, isEmpty);
    },
  );

  test(
    'given selected projects when reviewing a push then only their folders are read',
    () async {
      const overviews = [
        ProjectOverviewEntity(
          project: TrackedProjectEntity(name: 'a', path: '/code/a'),
          harness: ProjectHarnessEntity(
            folderExists: true,
            isGitRepository: true,
            files: [],
          ),
        ),
        ProjectOverviewEntity(
          project: TrackedProjectEntity(name: 'b', path: '/code/b'),
          harness: ProjectHarnessEntity(
            folderExists: true,
            isGitRepository: true,
            files: [],
          ),
        ),
      ];

      when(
        () => gitRepository.getUnpushedCommits(any()),
      ).thenAnswer((_) async => const Result.success([]));
      store
        ..state = ProjectsStoreState.success(overviews)
        ..selection = {'b'};

      await controller.startPushReview();

      expect(pushReviewStore.reviewedRepositories.single.name, 'b');
      expect(pushReviewStore.reviewedRepositories.single.path, '/code/b');
      expect(pushReviewStore.state, isA<PushReviewStoreSuccessState>());
    },
  );

  test(
    'given one selected project already open when opening the selection then only the other is added',
    () {
      settings.set(ProjectTrackerSettings.openProjects, ['app']);
      store.selection = {'app', 'music_lib'};

      controller.openSelectedInAgents();

      expect(settings.get(ProjectTrackerSettings.openProjects), [
        'app',
        'music_lib',
      ]);
    },
  );

  test(
    'given missing projects when cloning then each step is shown and the results replace the progress',
    () async {
      const cloned = GitActionResultEntity(
        repository: GitRepositoryEntity(name: 'a', path: '/code/a'),
        isSuccess: true,
      );
      const withoutRemote = GitActionResultEntity(
        repository: GitRepositoryEntity(name: 'b', path: '/code/b'),
        isSuccess: false,
      );
      when(() => accountRepository.cloneTrackedProjects(any())).thenAnswer(
        (_) => Stream.fromIterable(const [
          Result.success(
            CloneProgressEntity(total: 2, currentProjectName: 'a'),
          ),
          Result.success(
            CloneProgressEntity(
              total: 2,
              currentProjectName: 'b',
              results: [cloned],
            ),
          ),
          Result.success(
            CloneProgressEntity(total: 2, results: [cloned, withoutRemote]),
          ),
        ]),
      );
      final shownNames = <String?>{};
      store.addListener(
        () => shownNames.add(store.cloneProgress?.currentProjectName),
      );

      await controller.cloneSelected(noRemoteMessage: 'no remote');

      expect(shownNames, containsAll(['a', 'b']));
      expect(store.cloneProgress, isNull);
      expect(store.isBusy, isFalse);
      expect(store.gitResults, hasLength(2));
      expect(store.gitResults.last.output, 'no remote');
    },
  );

  test(
    'given no account set up when cloning then the failure is kept for the page to show',
    () async {
      when(() => accountRepository.cloneTrackedProjects(any())).thenAnswer(
        (_) => Stream.value(
          const Result.failure(AccountNotConfiguredFailure()),
        ),
      );

      await controller.cloneSelected(noRemoteMessage: 'no remote');

      expect(store.cloneFailure, isA<AccountNotConfiguredFailure>());
      expect(store.cloneProgress, isNull);
      expect(store.isBusy, isFalse);
    },
  );

  test(
    'given nothing missing when cloning then the page can say so until dismissed',
    () async {
      when(() => accountRepository.cloneTrackedProjects(any())).thenAnswer(
        (_) => Stream.value(
          const Result.success(CloneProgressEntity(total: 0)),
        ),
      );

      await controller.cloneSelected(noRemoteMessage: 'no remote');
      expect(store.cloneProgress?.hasNothingToClone, isTrue);
      expect(store.isBusy, isFalse);

      controller.dismissClone();
      expect(store.cloneProgress, isNull);
    },
  );
}
