import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/terminal_repository.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_store.dart';

import '../fake_terminal_process.dart';

class MockTerminalRepository extends Mock implements TerminalRepository {}

void main() {
  late MockTerminalRepository repository;
  late TerminalStore store;
  late TerminalController controller;
  late FakeTerminalProcess process;

  setUpAll(() => registerFallbackValue(const StartTerminalParamsEntity()));

  setUp(() {
    repository = MockTerminalRepository();
    store = TerminalStore();
    controller = TerminalController(repository, store: store);
    process = FakeTerminalProcess();

    when(() => repository.start(any())).thenAnswer(
      (_) async => Result.success(process),
    );
  });

  test(
    'given a started process when opening claude then it resumes on opus 5.5 in the folder and the panel opens',
    () async {
      await controller.openClaude(
        title: 'music_lib · Claude',
        workingDirectory: '/p/music_lib',
      );

      final params =
          verify(() => repository.start(captureAny())).captured.single
              as StartTerminalParamsEntity;
      expect(params.workingDirectory, '/p/music_lib');
      expect(
        params.initialCommand,
        "claude -r --model claude-opus-5-5 --name 'music_lib · Claude'",
      );
      expect(store.isOpen, isTrue);
      expect(store.activeSession?.title, 'music_lib · Claude');
    },
  );

  test(
    'given a session when the process prints and the user types then both flow',
    () async {
      await controller.openSession(title: 'Shell');
      final session = store.activeSession!;

      process.outputController.add('hello from pty');
      await Future<void>.delayed(Duration.zero);
      session.terminal.textInput('ls');
      session.terminal.resize(100, 30);

      expect(session.terminal.buffer.getText(), contains('hello from pty'));
      expect(process.written.join(), 'ls');
      expect(process.lastSize, (100, 30));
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
    'given group folders when opening claude then each is added and their CLAUDE.md loads',
    () async {
      await controller.openClaude(
        title: 'music · Claude',
        workingDirectory: '/t/groups/music',
        addDirectories: ['/p/violin_app', "/p/it's"],
      );

      final params =
          verify(() => repository.start(captureAny())).captured.single
              as StartTerminalParamsEntity;
      expect(
        params.initialCommand,
        'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1 claude -r --model claude-opus-5-5 '
        "--name 'music · Claude' "
        r"--add-dir '/p/violin_app' --add-dir '/p/it'\''s'",
      );
      expect(params.workingDirectory, '/t/groups/music');
    },
  );
}
