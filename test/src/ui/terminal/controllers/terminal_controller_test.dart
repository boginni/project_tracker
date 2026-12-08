import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_chat_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/agent_chat_repository.dart';
import 'package:project_tracker/src/domain/repositories/terminal_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/chat_entry.dart';
import 'package:project_tracker/src/ui/terminal/controllers/dock_section_enum.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_store.dart';

import '../fake_terminal_process.dart';

class MockTerminalRepository extends Mock implements TerminalRepository {}

class _MockAgentChatRepository extends Mock implements AgentChatRepository {}

class _MockAgentChatConnection extends Mock implements AgentChatConnection {}

void main() {
  late MockTerminalRepository repository;
  late TerminalStore store;
  late TerminalController controller;
  late FakeTerminalProcess process;
  late _MockAgentChatRepository chatRepository;

  setUpAll(() {
    registerFallbackValue(const StartTerminalParamsEntity());
    registerFallbackValue(const StartAgentChatParamsEntity());
    registerFallbackValue(const StartAgentTerminalParamsEntity(name: ''));
  });

  setUp(() {
    repository = MockTerminalRepository();
    store = TerminalStore();
    chatRepository = _MockAgentChatRepository();
    controller = TerminalController(
      repository,
      chatRepository,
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

  testWidgets(
    'given a session when the process prints and the user types then both flow on the next frame',
    (tester) async {
      await controller.openSession(title: 'Shell');
      final session = store.activeSession!;

      process.outputController.add('hello from pty');
      await tester.pump();
      await tester.pump();
      session.terminal.textInput('ls');
      session.terminal.resize(100, 30);

      expect(session.terminal.buffer.getText(), contains('hello from pty'));
      expect(process.written.join(), 'ls');
      expect(process.lastSize, (100, 30));
      session.close();
    },
  );

  test(
    'given a session when its process exits then the exit code is kept',
    () async {
      await controller.openSession(title: 'Shell');
      final id = store.activeSessionId!;

      process.exitCompleter.complete(3);
      await Future<void>.delayed(Duration.zero);

      expect(store.exitCodeOf(id), 3);
    },
  );

  test(
    'given two sessions when closing the active one then it is killed and the other becomes active',
    () async {
      await controller.openSession(title: 'first');
      final firstId = store.activeSessionId!;
      final second = FakeTerminalProcess();
      when(() => repository.start(any())).thenAnswer(
        (_) async => Result.success(second),
      );
      await controller.openSession(title: 'second');

      await controller.closeSession(store.activeSessionId!);

      expect(second.killed, isTrue);
      expect(store.sessions.map((s) => s.id), [firstId]);
      expect(store.activeSessionId, firstId);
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

  test('given a width when resizing the panel then it stays within bounds', () {
    controller.resizePanel(-10000);
    expect(store.panelWidth, TerminalStore.minPanelWidth);

    controller.resizePanel(100000);
    expect(store.panelWidth, TerminalStore.maxPanelWidth);
  });

  test(
    'given a flutter run session when using its controls then the keys and the run command reach the terminal',
    () async {
      await controller.openSession(
        title: 'app · Run (linux)',
        initialCommand: "flutter run -d 'linux'",
        isFlutterRun: true,
      );
      final id = store.activeSessionId!;
      process.written.clear();

      controller.sendKey(id, 'r');
      controller.sendKey(id, 'R');
      controller.runAgain(id);

      expect(store.flutterRunCommandOf(id), "flutter run -d 'linux'");
      expect(process.written, ['r', 'R', "flutter run -d 'linux'\r"]);
    },
  );

  test(
    'given a plain shell when opened then it has no flutter run controls',
    () async {
      await controller.openSession(title: 'Shell', initialCommand: 'ls');

      expect(store.flutterRunCommandOf(store.activeSessionId!), isNull);
    },
  );

  test(
    'given an agent terminal and a run when switching sections then each section keeps its own tabs and selection',
    () async {
      await controller.openSession(title: 'app · Claude');
      final agentId = store.activeSessionId!;
      await controller.openSession(
        title: 'app · Run (linux)',
        initialCommand: "flutter run -d 'linux'",
        isFlutterRun: true,
      );
      final runId = store.activeSessionId!;

      expect(store.section, DockSectionEnum.runs);
      expect(store.sessionsIn(DockSectionEnum.runs).map((s) => s.id), [runId]);
      expect(store.sessionsIn(DockSectionEnum.agents).map((s) => s.id), [
        agentId,
      ]);

      controller.selectSection(DockSectionEnum.agents);
      expect(store.activeSessionId, agentId);

      await controller.closeSession(runId);
      controller.selectSection(DockSectionEnum.runs);
      expect(store.activeSessionId, isNull);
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

      final chat = store.chats.single;
      expect(chat.sessionId, 's1');
      expect(chat.contextTokens, 100);
      expect(
        chat.entries.whereType<UserChatEntry>().map((entry) => entry.text),
        ['Run the tests'],
      );
    },
  );
}
