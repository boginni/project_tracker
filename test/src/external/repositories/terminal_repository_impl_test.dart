import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/agent_session_datasource.dart';
import 'package:project_tracker/src/external/datasources/claude_cli_datasource.dart';
import 'package:project_tracker/src/external/datasources/terminal_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/terminal_repository_impl.dart';
import 'package:project_tracker/src/external/settings/claude_settings.dart';

import '../../ui/terminal/fake_terminal_process.dart';

class MockTerminalDatasource extends Mock implements TerminalDatasource {}

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

void main() {
  late MockTerminalDatasource datasource;
  late _MockTrackerDatasource tracker;
  late TerminalRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const StartTerminalParamsEntity());
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    datasource = MockTerminalDatasource();
    tracker = _MockTrackerDatasource();
    repository = TerminalRepositoryImpl(
      datasource,
      const ClaudeCliDatasource(),
      const AgentSessionDatasource(''),
      tracker,
    );
    when(
      () => tracker.addAgentSession(
        id: any(named: 'id'),
        name: any(named: 'name'),
        startedAt: any(named: 'startedAt'),
      ),
    ).thenAnswer((_) async {});
  });

  test(
    'given the datasource starts when starting then the process is returned',
    () async {
      final process = FakeTerminalProcess();
      when(() => datasource.start(any())).thenAnswer((_) async => process);

      final result = await repository.start(const StartTerminalParamsEntity());

      expect(result.success, same(process));
    },
  );

  test(
    'given a missing folder when starting then the failure is kept',
    () async {
      when(() => datasource.start(any())).thenThrow(
        const ProjectFolderNotFoundFailure('/nope', StackTrace.empty),
      );

      final result = await repository.start(
        const StartTerminalParamsEntity(workingDirectory: '/nope'),
      );

      expect(result.failure, isA<ProjectFolderNotFoundFailure>());
    },
  );

  test(
    'given an agent terminal when starting it then the shell runs the agent command in the folder',
    () async {
      final process = FakeTerminalProcess();
      when(() => datasource.start(any())).thenAnswer((_) async => process);

      final result = await repository.startAgent(
        const StartAgentTerminalParamsEntity(
          name: 'app',
          workingDirectory: '/p/app',
        ),
      );

      final params =
          verify(() => datasource.start(captureAny())).captured.single
              as StartTerminalParamsEntity;
      expect(result.success, same(process));
      expect(params.workingDirectory, '/p/app');
      expect(
        params.initialCommand,
        const ClaudeCliDatasource().terminalCommand(
          const StartAgentTerminalParamsEntity(name: 'app'),
        ),
      );
      expect(params.environment, isEmpty);
      verifyNever(
        () => tracker.addAgentSession(
          id: any(named: 'id'),
          name: any(named: 'name'),
          startedAt: any(named: 'startedAt'),
        ),
      );
    },
  );

  test(
    'given an agent terminal with a prompt when starting it then the prompt is handed to the shell in its environment',
    () async {
      when(
        () => datasource.start(any()),
      ).thenAnswer((_) async => FakeTerminalProcess());

      await repository.startAgent(
        const StartAgentTerminalParamsEntity(name: 'app', prompt: 'audit'),
      );

      final params =
          verify(() => datasource.start(captureAny())).captured.single
              as StartTerminalParamsEntity;
      expect(params.environment, {
        agentPromptVariable: 'audit',
      });
    },
  );

  test(
    'given agents with and without a session id when starting them with a task then each session is saved as an agent run',
    () async {
      when(
        () => datasource.start(any()),
      ).thenAnswer((_) async => FakeTerminalProcess());

      await repository.startAgent(
        const StartAgentTerminalParamsEntity(
          name: 'music · Sync',
          prompt: 'audit',
          sessionId: 's1',
        ),
      );
      await repository.startAgent(
        const StartAgentTerminalParamsEntity(name: 'app', prompt: 'commit'),
      );

      final ids = verify(
        () => tracker.addAgentSession(
          id: captureAny(named: 'id'),
          name: any(named: 'name'),
          startedAt: any(named: 'startedAt'),
        ),
      ).captured;
      final commands = [
        for (final params in verify(
          () => datasource.start(captureAny()),
        ).captured)
          (params as StartTerminalParamsEntity).initialCommand,
      ];
      expect(ids.first, 's1');
      expect(commands.first, contains("--session-id 's1'"));
      expect(commands.last, contains("--session-id '${ids.last}'"));
    },
  );
}
