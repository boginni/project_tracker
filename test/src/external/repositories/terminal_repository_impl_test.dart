import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/claude_cli_datasource.dart';
import 'package:project_tracker/src/external/datasources/terminal_datasource.dart';
import 'package:project_tracker/src/external/repositories/terminal_repository_impl.dart';

import '../../ui/terminal/fake_terminal_process.dart';

class MockTerminalDatasource extends Mock implements TerminalDatasource {}

void main() {
  late MockTerminalDatasource datasource;
  late TerminalRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(const StartTerminalParamsEntity()));

  setUp(() {
    datasource = MockTerminalDatasource();
    repository = TerminalRepositoryImpl(
      datasource,
      const ClaudeCliDatasource(),
    );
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
    },
  );
}
