import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../datasources/terminal_datasource.dart';
import '../datasources/tracker_datasource.dart';

class TerminalRepositoryImpl implements TerminalRepository {
  final TerminalDatasource datasource;
  final AgentCommandRepository commandRepository;
  final AgentRunsRepository runsRepository;
  final TrackerDatasource trackerDatasource;

  const TerminalRepositoryImpl(
    this.datasource,
    this.commandRepository,
    this.runsRepository,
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
      final newSessionId = isNewAgentRun
          ? params.sessionId ?? runsRepository.newSessionId()
          : null;
      final identified = newSessionId == null
          ? params
          : params.withSessionId(newSessionId);

      if (newSessionId != null) {
        await trackerDatasource.addAgentSession(
          id: newSessionId,
          name: params.name,
          startedAt: DateTime.now(),
        );
      }

      final commandResult = commandRepository.commandOf(identified);

      if (commandResult.isFailure) {
        return Result.failure(commandResult.failure);
      }

      return await start(
        StartTerminalParamsEntity(
          workingDirectory: identified.workingDirectory,
          initialCommand: commandResult.success.command,
          environment: commandResult.success.environment,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
