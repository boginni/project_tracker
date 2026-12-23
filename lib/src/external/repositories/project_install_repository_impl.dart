import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_install_repository.dart';
import '../datasources/project_install_datasource.dart';

class ProjectInstallRepositoryImpl implements ProjectInstallRepository {
  const ProjectInstallRepositoryImpl(this.datasource);

  final ProjectInstallDatasource datasource;

  @override
  Future<Result<StartTerminalParamsEntity>> getInstallCommand(
    String projectPath,
  ) async {
    try {
      String quoted(String text) => "'${text.replaceAll("'", r"'\''")}'";

      final ownScript = await datasource.findOwnScript(projectPath);

      if (ownScript != null) {
        return Result.success(
          StartTerminalParamsEntity(
            workingDirectory: projectPath,
            initialCommand: 'bash ${quoted(ownScript)}',
          ),
        );
      }

      final isFlutterDesktopApp = await datasource.isFlutterDesktopApp(
        projectPath,
      );
      final hasDefaultScript = await datasource.hasDefaultScript();

      if (isFlutterDesktopApp == false || hasDefaultScript == false) {
        return Result.failure(
          InstallScriptNotFoundFailure(projectPath, StackTrace.current),
        );
      }

      final defaultScript = quoted(datasource.defaultScriptPath);

      return Result.success(
        StartTerminalParamsEntity(
          workingDirectory: projectPath,
          initialCommand: 'bash $defaultScript ${quoted(projectPath)}',
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
