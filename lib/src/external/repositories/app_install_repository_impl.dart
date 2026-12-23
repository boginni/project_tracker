import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/app_install_repository.dart';
import '../datasources/app_install_datasource.dart';

class AppInstallRepositoryImpl implements AppInstallRepository {
  const AppInstallRepositoryImpl(this.datasource);

  final AppInstallDatasource datasource;

  @override
  Future<Result<StartTerminalParamsEntity>> getReinstallCommand() async {
    try {
      final folder = datasource.repositoryFolder;

      if (await datasource.hasInstallScript() == false) {
        return Result.failure(
          InstallScriptNotFoundFailure(folder, StackTrace.current),
        );
      }

      return Result.success(
        StartTerminalParamsEntity(
          workingDirectory: folder,
          initialCommand: datasource.reinstallCommand,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
