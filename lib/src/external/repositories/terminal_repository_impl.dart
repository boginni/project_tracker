import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/terminal_process_entity.dart';
import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../datasources/terminal_datasource.dart';

class TerminalRepositoryImpl implements TerminalRepository {
  final TerminalDatasource datasource;

  const TerminalRepositoryImpl(this.datasource);

  @override
  Future<Result<TerminalProcessEntity>> start(
    StartTerminalParamsEntity params,
  ) async {
    try {
      return Result.success(await datasource.start(params));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
