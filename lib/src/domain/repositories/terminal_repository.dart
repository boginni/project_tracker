import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/terminal_process_entity.dart';
import '../dto/params/start_terminal_params_entity.dart';

abstract interface class TerminalRepository {
  Future<Result<TerminalProcessEntity>> start(
    StartTerminalParamsEntity params,
  );
}
