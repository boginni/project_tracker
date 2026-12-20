import 'package:feature_settings/feature_settings.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/channels/agent_chat_channel.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_chat_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/chat_permission_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/repositories/agent_chat_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/domain/repositories/terminal_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

import '../fake_terminal_process.dart';

class MockTerminalRepository extends Mock implements TerminalRepository {}

class _MockAgentChatRepository extends Mock implements AgentChatRepository {}

class _MockAgentChatConnection extends Mock implements AgentChatChannel {}

class _MockProjectRepository extends Mock implements ProjectRepository {}

void main() {
  late MockTerminalRepository repository;
  late TerminalDockStore<AgentChatStore> store;
  late TerminalController controller;
  late FakeTerminalProcess process;
  late _MockAgentChatRepository chatRepository;
  late Settings settings;
  late _MockProjectRepository projectRepository;

  setUpAll(() {
    registerFallbackValue(const StartTerminalParamsEntity());
    registerFallbackValue(const StartAgentChatParamsEntity());
    registerFallbackValue(const StartAgentTerminalParamsEntity(name: ''));
  });

  setUp(() {
    repository = MockTerminalRepository();
    store = TerminalDockStore();
    chatRepository = _MockAgentChatRepository();
    settings = Settings(
      InMemorySettingsDatasource(),
      plugins: const [ProjectTrackerSettings()],
    );
    projectRepository = _MockProjectRepository();
    controller = TerminalController(
      repository,
      chatRepository,
      settings,
      projectRepository,
      store: store,
    );
    process = FakeTerminalProcess();

    when(() => repository.start(any())).thenAnswer(
      (_) async => Result.success(process),
    );
    when(() => repository.startAgent(any())).thenAnswer(
      (_) async => Result.success(process),
    );
  });

  test(
    'given a started process when opening claude then an agent terminal named after the tab starts in the folder and the panel opens',
    () async {
      await controller.openClaude(
        title: 'music_lib · Claude',
        workingDirectory: '/p/music_lib',
      );

      final params =
          verify(() => repository.startAgent(captureAny())).captured.single
              as StartAgentTerminalParamsEntity;
      expect(params.name, 'music_lib · Claude');
      expect(params.workingDirectory, '/p/music_lib');
      expect(store.isOpen, isTrue);
      expect(store.activeSession?.title, 'music_lib · Claude');
    },
  );

  test(
    'given auto mode saved when opening claude then the terminal starts in auto mode',
    () async {
      settings.set(
        ProjectTrackerSettings.chatPermissionMode,
        ChatPermissionModeEnum.auto,
      );

      await controller.openClaude(title: 'app');

      final params =
          verify(() => repository.startAgent(captureAny())).captured.single
              as StartAgentTerminalParamsEntity;
      expect(params.permissionMode, ChatPermissionModeEnum.auto);
    },
  );

  test(
    'given a failing start when opening then the failure is shown and thrown',
    () async {
      when(() => repository.start(any())).thenAnswer(
        (_) async => const Result.failure(TestFailure()),
      );

      await expectLater(
        controller.openSession(title: 'x'),
        throwsA(isA<TestFailure>()),
      );

      expect(store.isOpen, isTrue);
      expect(store.failure, isA<TestFailure>());
      expect(store.sessions, isEmpty);
    },
  );

  test(
    'given a flutter run session when opened then it goes to runs with its command',
    () async {
      await controller.openSession(
        title: 'app · Run (linux)',
        initialCommand: "flutter run -d 'linux'",
        isFlutterRun: true,
      );

      expect(store.section, DockSectionEnum.runs);
      expect(
        store.runCommandOf(store.activeSessionId ?? ''),
        "flutter run -d 'linux'",
      );
    },
  );

  test(
    'given a plain shell when opened then it has no flutter run controls',
    () async {
      await controller.openSession(title: 'Shell', initialCommand: 'ls');

      expect(store.runCommandOf(store.activeSessionId ?? ''), isNull);
    },
  );

  test(
    'given an earlier session when resuming it in a chat then its messages are shown before new ones',
    () async {
      final connection = _MockAgentChatConnection();
      when(
        () => connection.events,
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => chatRepository.start(any()),
      ).thenAnswer((_) async => Result.success(connection));
      when(() => chatRepository.history('s1')).thenAnswer(
        (_) async => const Result.success([
          ChatUserMessageEventEntity('Run the tests'),
          ChatTurnFinishedEventEntity(isError: false, contextTokens: 100),
        ]),
      );

      await controller.openChat(title: 'app · Old', resumeSessionId: 's1');

      final chat = store.tabs.single;
      expect(chat.sessionId, 's1');
      expect(chat.contextTokens, 100);
      expect(
        chat.entries.whereType<UserChatEntryEntity>().map(
          (entry) => entry.text,
        ),
        ['Run the tests'],
      );
    },
  );

  test(
    'given auto mode saved when opening a chat then it starts in auto mode',
    () async {
      final connection = _MockAgentChatConnection();
      when(
        () => connection.events,
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => chatRepository.start(any()),
      ).thenAnswer((_) async => Result.success(connection));
      settings.set(
        ProjectTrackerSettings.chatPermissionMode,
        ChatPermissionModeEnum.auto,
      );

      await controller.openChat(title: 'app · Chat');

      final params =
          verify(() => chatRepository.start(captureAny())).captured.single
              as StartAgentChatParamsEntity;
      expect(params.permissionMode, ChatPermissionModeEnum.auto);
      expect(store.tabs.single.isAutoMode, isTrue);
    },
  );

  test(
    'given a chat in a folder of a tracked project when opening it then it knows the project',
    () async {
      final connection = _MockAgentChatConnection();
      when(
        () => connection.events,
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => chatRepository.start(any()),
      ).thenAnswer((_) async => Result.success(connection));
      when(projectRepository.getProjectIdentities).thenAnswer(
        (_) async => const Result.success([
          ProjectIdentityEntity(name: 'other', path: '/p/other'),
          ProjectIdentityEntity(
            name: 'music_lib',
            path: '/p/music_lib',
            description: 'Music packages',
          ),
        ]),
      );

      await controller.openChat(
        title: 'Chat',
        workingDirectory: '/p/music_lib/packages/audio',
        isShown: false,
      );

      final chat = store.tabs.single;
      expect(chat.project?.name, 'music_lib');
      expect(chat.workingDirectory, '/p/music_lib/packages/audio');
      expect(store.activeTab, isNull);
    },
  );
}
