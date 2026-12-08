import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/params/start_agent_terminal_params_entity.dart';
import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../datasources/claude_cli_datasource.dart';
import '../datasources/terminal_datasource.dart';

class TerminalRepositoryImpl implements TerminalRepository {
  final TerminalDatasource datasource;
  final ClaudeCliDatasource claudeCliDatasource;

  const TerminalRepositoryImpl(this.datasource, this.claudeCliDatasource);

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
  ) => start(
    StartTerminalParamsEntity(
      workingDirectory: params.workingDirectory,
      initialCommand: claudeCliDatasource.terminalCommand(params),
    ),
  );
}
