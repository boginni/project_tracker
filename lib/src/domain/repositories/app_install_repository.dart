import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/params/start_terminal_params_entity.dart';

/// Building and installing this app again, from its own repository.
abstract interface class AppInstallRepository {
  /// What a terminal runs to reinstall the app.
  Future<Result<StartTerminalParamsEntity>> getReinstallCommand();
}
