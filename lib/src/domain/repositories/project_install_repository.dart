import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/params/start_terminal_params_entity.dart';

abstract interface class ProjectInstallRepository {
  /// Returns what a terminal runs to install the project at [projectPath].
  ///
  /// Runs the project's own install script when [projectPath] has one, else
  /// the default script, which builds a Flutter Linux app.
  Future<Result<StartTerminalParamsEntity>> getInstallCommand(
    String projectPath,
  );
}
