import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/channels/agent_chat_channel.dart';
import 'package:project_tracker/src/domain/dto/entities/agent_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/claude_session_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/token_usage_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/claude_session_status_enum.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/repositories/agent_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_activity_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_controller.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

import '../../terminal/fake_terminal_process.dart';

class _MockAgentRepository extends Mock implements AgentRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockAgentChatChannel extends Mock implements AgentChatChannel {}

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockActivityRepository extends Mock
    implements ProjectActivityRepository {}

class _MockGitRepository extends Mock implements GitOperationsRepository {}

AgentEntity _agent({required int pid, int? parentPid}) => AgentEntity(
  session: ClaudeSessionEntity(
    pid: pid,
    parentPid: parentPid,
    sessionId: 's$pid',
    name: 'agent',
    workingDirectory: '/tmp',
    status: ClaudeSessionStatusEnum.idle,
  ),
  usage: TokenUsageEntity.zero,
);

void main() {
  setUpAll(() {
    registerFallbackValue(<GitRepositoryEntity>[]);
  });

  late TerminalDockStore<AgentChatStore> dock;
  late AgentsController controller;
  late _MockProjectRepository projectRepository;
  late _MockGitRepository gitRepository;
  late Settings settings;
  late AgentsStore store;

  setUp(() {
    final terminalController = _MockTerminalController();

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
    controller = AgentsController(
      _MockAgentRepository(),
      projectRepository,
      _MockActivityRepository(),
      gitRepository,
      settings,
      store: store,
      terminalController: terminalController,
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
            .workingTree
            ?.behind,
        2,
      );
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
}
