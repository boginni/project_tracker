import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:project_tracker/src/domain/repositories/project_setup_repository.dart';
import 'package:project_tracker/src/ui/agents/controllers/project_setup_controller.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_store.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_controller.dart';
import 'package:project_tracker/src/domain/repositories/secrets_repository.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_git_controller.dart';
import 'package:project_tracker/src/domain/repositories/git_remote_repository.dart';
import 'package:project_tracker/src/ui/git_remotes/controllers/git_remotes_controller.dart';
import 'package:project_tracker/src/ui/git_remotes/controllers/git_remotes_store.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/project_install_repository.dart';
import 'package:project_tracker/src/domain/dto/entities/agent_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/agent_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_activity_repository.dart';
import 'package:project_tracker/src/domain/dto/entities/run_option_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/run_target_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/run_option_kind_enum.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_run_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_controller.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_in_target_enum.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../terminal/fake_terminal_process.dart';

class _MockAgentRepository extends Mock implements AgentRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockAgentChatChannel extends Mock implements AgentChatChannel {}

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockActivityRepository extends Mock
    implements ProjectActivityRepository {}

class _MockGitRepository extends Mock implements GitOperationsRepository {}

class _MockRunRepository extends Mock implements ProjectRunRepository {}

class _MockGitRemoteRepository extends Mock implements GitRemoteRepository {}

class _MockInstallRepository extends Mock implements ProjectInstallRepository {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

AgentEntity _agent({required int pid, int? parentPid}) => AgentEntity(
  session: LiveAgentSessionEntity(
    pid: pid,
    parentPid: parentPid,
    sessionId: 's$pid',
    name: 'agent',
    workingDirectory: '/tmp',
    status: LiveAgentSessionStatusEnum.idle,
  ),
  usage: TokenUsageEntity.zero,
);

class _MockSecretsRepository extends Mock implements SecretsRepository {}

class _MockSetupRepository extends Mock implements ProjectSetupRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(<GitRepositoryEntity>[]);
  });

  late TerminalDockStore<AgentChatStore> dock;
  late AgentsController controller;
  late _MockProjectRepository projectRepository;
  late _MockGitRepository gitRepository;
  late _MockRunRepository runRepository;
  late _MockDesktopRepository desktopRepository;
  late _MockInstallRepository installRepository;
  late _MockSecretsRepository secretsRepository;
  late _MockTerminalController terminalController;
  late Settings settings;
  late AgentsStore store;

  setUp(() {
    terminalController = _MockTerminalController();
    runRepository = _MockRunRepository();

    dock = TerminalDockStore();
    projectRepository = _MockProjectRepository();
    gitRepository = _MockGitRepository();
    when(() => gitRepository.getUnpushedCommits(any())).thenAnswer(
      (invocation) async => Result.success([
        for (final repository
            in invocation.positionalArguments.single
                as List<GitRepositoryEntity>)
          UnpushedCommitsEntity(
            repository: repository,
            workingTree: const WorkingTreeEntity(branch: 'main', behind: 2),
            commitCount: 1,
          ),
      ]),
    );
    settings = Settings(
      InMemorySettingsDatasource(),
      plugins: const [ProjectTrackerSettings()],
    );
    store = AgentsStore();
    when(() => terminalController.store).thenReturn(dock);
    desktopRepository = _MockDesktopRepository();
    installRepository = _MockInstallRepository();
    secretsRepository = _MockSecretsRepository();
    when(
      () => secretsRepository.getSecretPaths(any()),
    ).thenAnswer((_) async => const Result.success([]));
    controller = AgentsController(
      _MockAgentRepository(),
      projectRepository,
      _MockActivityRepository(),
      gitRepository,
      runRepository,
      desktopRepository,
      installRepository,
      secretsRepository,
      settings,
      store: store,
      terminalController: terminalController,
      gitRemotesController: GitRemotesController(
        _MockGitRemoteRepository(),
        store: GitRemotesStore(),
      ),
      setupController: ProjectSetupController(
        _MockSetupRepository(),
        terminalController: terminalController,
      ),
      gitController: OpenProjectGitController(
        gitRepository,
        terminalController: terminalController,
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
          store: PushReviewStore(),
        ),
      ),
      secretsController: SecretsController(
        _MockSecretsRepository(),
        settings,
        store: SecretsStore(),
      ),
    );
  });

  test(
    'given a chat opened in the app before its first message when looking up its agent then it is found by its process',
    () {
      final channel = _MockAgentChatChannel();
      when(() => channel.pid).thenReturn(42);
      dock.addTab(
        AgentChatStore(id: 'c1', title: 'Chat')..connection = channel,
      );

      expect(controller.dockIdOf(_agent(pid: 42, parentPid: 7)), 'c1');
    },
  );

  test(
    'given chats from a broadcast and others when listing broadcast chats then only the open broadcast ones are listed',
    () {
      dock
        ..addTab(AgentChatStore(id: 'b1', title: 'B', isFromBroadcast: true))
        ..addTab(
          AgentChatStore(id: 'b2', title: 'B', isFromBroadcast: true)
            ..isClosed = true,
        )
        ..addTab(AgentChatStore(id: 'c1', title: 'C'));

      expect(controller.broadcastChats.map((chat) => chat.id), ['b1']);
    },
  );

  test(
    'given a terminal of the app when looking up the agent in its shell then the terminal is found',
    () {
      final process = FakeTerminalProcess();
      final session = TerminalSession(id: 't1', title: 'T', process: process);
      dock.addSession(session);

      expect(
        controller.dockIdOf(_agent(pid: 43, parentPid: process.pid)),
        't1',
      );
    },
  );

  test(
    'given an agent the app did not start when looking it up then it is outside the app',
    () {
      dock.addTab(AgentChatStore(id: 'c1', title: 'Still starting'));

      expect(controller.dockIdOf(_agent(pid: 44, parentPid: 7)), isNull);
    },
  );

  test(
    'given two open projects when loading them then they keep their order and a missing one is left out',
    () async {
      when(projectRepository.getProjectIdentities).thenAnswer(
        (_) async => const Result.success([
          ProjectIdentityEntity(name: 'app', path: '/p/app'),
          ProjectIdentityEntity(name: 'music_lib', path: '/p/music_lib'),
        ]),
      );

      await controller.loadOpenProjects(['music_lib', 'gone', 'app']);

      expect(store.openProjects.map((card) => card.project.name), [
        'music_lib',
        'app',
      ]);
      await pumpEventQueue();
      expect(
        (store.openProjects.last.state as OpenProjectGitSuccessState)
            .git
            .toPull,
        2,
      );
    },
  );

  test(
    'given an open group of two projects '
    'when it loads '
    "then its card sums both projects' git counts, and closing it forgets it",
    () async {
      const music = ProjectIdentityEntity(
        name: 'Music',
        path: '/t/groups/music',
        memberPaths: ['/p/tuner', '/p/piano'],
      );
      when(
        projectRepository.getGroupIdentities,
      ).thenAnswer((_) async => const Result.success([music]));
      settings.set(ProjectTrackerSettings.openGroups, ['music']);

      await controller.loadOpenGroups(['music']);
      await pumpEventQueue();

      final card = store.openCards.single;
      final git = (card.state as OpenProjectGitSuccessState).git;
      expect(card.project.isGroup, isTrue);
      expect(git.toPush, 2);
      expect(git.toPull, 4);

      controller.closeProject(music);

      expect(settings.get(ProjectTrackerSettings.openGroups), isEmpty);
    },
  );

  test(
    'given a group whose members keep secrets when its card loads then it '
    'counts the secret files of every member',
    () async {
      const music = ProjectIdentityEntity(
        name: 'Music',
        path: '/t/groups/music',
        memberPaths: ['/p/tuner', '/p/piano'],
      );
      when(
        () => secretsRepository.getSecretPaths('/p/tuner'),
      ).thenAnswer((_) async => const Result.success(['.env']));
      when(() => secretsRepository.getSecretPaths('/p/piano')).thenAnswer(
        (_) async =>
            const Result.success(['.env', 'lib/firebase_options.dart']),
      );
      when(
        projectRepository.getGroupIdentities,
      ).thenAnswer((_) async => const Result.success([music]));

      await controller.loadOpenGroups(['music']);
      await pumpEventQueue();

      expect(store.openCards.single.secretCount, 3);
    },
  );

  test(
    'given open projects when they load again then each card keeps its store',
    () async {
      when(projectRepository.getProjectIdentities).thenAnswer(
        (_) async => const Result.success([
          ProjectIdentityEntity(name: 'app', path: '/p/app'),
          ProjectIdentityEntity(name: 'music_lib', path: '/p/music_lib'),
        ]),
      );

      await controller.loadOpenProjects(['app']);
      final appCard = store.openProjects.single;
      await controller.loadOpenProjects(['app', 'music_lib']);

      expect(store.openProjects.first, same(appCard));
      expect(store.openProjects, hasLength(2));
    },
  );

  test(
    'given an open project when closing it then it leaves the saved list',
    () {
      settings.set(ProjectTrackerSettings.openProjects, ['app', 'music_lib']);

      controller.closeProject(
        const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      );

      expect(settings.get(ProjectTrackerSettings.openProjects), ['music_lib']);
    },
  );

  test(
    'given a saved run option '
    'when it is run from the More menu '
    'then it opens in the runs section, in the project folder',
    () async {
      const server = RunOptionEntity(
        name: 'Server',
        kind: RunOptionKindEnum.shell,
        command: 'dart run',
      );
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      );
      when(() => runRepository.runTargetOf('app', server)).thenAnswer(
        (invocation) async => const Result.success(
          RunTargetEntity(
            projectName: 'app',
            path: '/p/app',
            device: 'linux',
            command: 'dart run',
          ),
        ),
      );
      when(
        () => terminalController.openSession(
          title: any(named: 'title'),
          workingDirectory: any(named: 'workingDirectory'),
          initialCommand: any(named: 'initialCommand'),
          isFlutterRun: any(named: 'isFlutterRun'),
        ),
      ).thenAnswer((invocation) async {});

      await controller.runOption(card, server);

      verify(
        () => terminalController.openSession(
          title: 'app · Server',
          workingDirectory: '/p/app',
          initialCommand: 'dart run',
          isFlutterRun: true,
        ),
      ).called(1);
    },
  );

  test(
    'given a group of two servers, one already running '
    'when the group is run and then stopped '
    'then only the other one starts, and stopping closes both',
    () async {
      const api = RunOptionEntity(
        name: 'Api',
        kind: RunOptionKindEnum.shell,
        command: 'dart run api',
      );
      const worker = RunOptionEntity(
        name: 'Worker',
        kind: RunOptionKindEnum.shell,
        command: 'dart run worker',
      );
      const servers = RunOptionEntity(
        name: 'Servers',
        kind: RunOptionKindEnum.group,
        members: ['Api', 'Worker'],
      );
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      )..runOptions = const [api, worker, servers];
      dock.addSession(
        TerminalSession(
          id: 'api',
          title: 'app · Api',
          process: FakeTerminalProcess(),
        ),
        runCommand: 'dart run api',
      );
      when(() => runRepository.runTargetOf('app', worker)).thenAnswer(
        (invocation) async => const Result.success(
          RunTargetEntity(
            projectName: 'app',
            path: '/p/app',
            device: 'linux',
            command: 'dart run worker',
          ),
        ),
      );
      when(
        () => terminalController.openSession(
          title: any(named: 'title'),
          workingDirectory: any(named: 'workingDirectory'),
          initialCommand: any(named: 'initialCommand'),
          isFlutterRun: any(named: 'isFlutterRun'),
        ),
      ).thenAnswer((invocation) async {});
      when(
        () => terminalController.closeSession(any()),
      ).thenAnswer((invocation) async {});

      await controller.runOption(card, servers);

      verify(
        () => terminalController.openSession(
          title: 'app · Worker',
          workingDirectory: '/p/app',
          initialCommand: 'dart run worker',
          isFlutterRun: true,
        ),
      ).called(1);
      verifyNever(() => runRepository.runTargetOf('app', api));

      await controller.stopOption(card, servers);

      verify(() => terminalController.closeSession('api')).called(1);
    },
  );

  test(
    'given an open project '
    'when it is opened in the terminal from the More menu '
    "then the user's terminal starts in the project folder",
    () async {
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      );
      when(
        () => desktopRepository.openInTerminal('/p/app'),
      ).thenAnswer((invocation) async => const Result.success());

      await controller.openIn(card, OpenInTargetEnum.terminal);

      verify(() => desktopRepository.openInTerminal('/p/app')).called(1);
      verifyNever(() => desktopRepository.openInFiles(any()));
    },
  );

  test(
    'given a project when Install is chosen from the More menu '
    'then its install command opens in the drawer, in the project folder',
    () async {
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      );
      when(() => installRepository.getInstallCommand('/p/app')).thenAnswer(
        (invocation) async => const Result.success(
          StartTerminalParamsEntity(
            workingDirectory: '/p/app',
            initialCommand: "bash 'install.sh'",
          ),
        ),
      );
      when(
        () => terminalController.openSession(
          title: any(named: 'title'),
          workingDirectory: any(named: 'workingDirectory'),
          initialCommand: any(named: 'initialCommand'),
          isFlutterRun: any(named: 'isFlutterRun'),
        ),
      ).thenAnswer((invocation) async {});

      await controller.install(card, title: 'Install app');

      verify(
        () => terminalController.openSession(
          title: 'Install app',
          workingDirectory: '/p/app',
          initialCommand: "bash 'install.sh'",
          isFlutterRun: true,
        ),
      ).called(1);
    },
  );

  test(
    'given a card whose run options load when opening its Run menu then its device loads with them',
    () async {
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      );
      when(
        () => runRepository.getRunOptions('app'),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => runRepository.getRunDeviceOf('app'),
      ).thenAnswer((_) async => const Result.success('macos'));

      await controller.loadRunOptions(card);

      expect(card.runDevice, 'macos');
    },
  );

  test(
    'given a device picked in the Run menu when saving it then the project keeps it and the card shows it',
    () async {
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
      )..runDevice = 'linux';
      when(
        () => runRepository.setProjectDevice('app', 'chrome'),
      ).thenAnswer((_) async => const Result.success(null));

      await controller.setRunDeviceOf(card, 'chrome');

      verify(() => runRepository.setProjectDevice('app', 'chrome')).called(1);
      expect(card.runDevice, 'chrome');
    },
  );
}
