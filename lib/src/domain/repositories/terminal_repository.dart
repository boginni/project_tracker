import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/params/start_agent_terminal_params_entity.dart';
import '../dto/params/start_terminal_params_entity.dart';

abstract interface class TerminalRepository {
  Future<Result<TerminalProcess>> start(
    StartTerminalParamsEntity params,
  );

  Future<Result<TerminalProcess>> startAgent(
    StartAgentTerminalParamsEntity params,
  );
}
