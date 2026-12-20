import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/params/start_agent_terminal_params_entity.dart';
import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../datasources/agent_session_datasource.dart';
import '../datasources/claude_cli_datasource.dart';
import '../datasources/terminal_datasource.dart';
import '../datasources/tracker_datasource.dart';

class TerminalRepositoryImpl implements TerminalRepository {
  final TerminalDatasource datasource;
  final ClaudeCliDatasource claudeCliDatasource;
  final AgentSessionDatasource agentSessionDatasource;
  final TrackerDatasource trackerDatasource;

  const TerminalRepositoryImpl(
    this.datasource,
    this.claudeCliDatasource,
    this.agentSessionDatasource,
    this.trackerDatasource,
  );

  @override
  Future<Result<TerminalProcess>> start(
    StartTerminalParamsEntity params,
  ) async {
    try {
      return Result.success(await datasource.start(params));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TerminalProcess>> startAgent(
    StartAgentTerminalParamsEntity params,
  ) async {
    try {
      final isNewAgentRun = params.isAgentRun && params.resumeSessionId == null;
      final identified = isNewAgentRun
          ? params.withSessionId(
              params.sessionId ?? agentSessionDatasource.newSessionId(),
            )
          : params;

      if (isNewAgentRun) {
        await trackerDatasource.addAgentSession(
          id: identified.sessionId!,
          name: params.name,
          startedAt: DateTime.now(),
        );
      }

      return await start(
        StartTerminalParamsEntity(
          workingDirectory: identified.workingDirectory,
          initialCommand: claudeCliDatasource.terminalCommand(identified),
          environment: claudeCliDatasource.terminalEnvironment(identified),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
