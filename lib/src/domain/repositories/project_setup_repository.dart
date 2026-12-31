import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/setup_step_entity.dart';
import '../dto/params/start_terminal_params_entity.dart';

abstract interface class ProjectSetupRepository {
  /// Returns the steps saved for [projectName], or its default ones.
  Future<Result<List<SetupStepEntity>>> getSteps(String projectName);

  Future<Result<List<SetupStepEntity>>> getDefaultSteps(String projectName);

  /// Saves [steps]; the default ones aren't saved, so they keep up with it.
  Future<Result<void>> setSteps(
    String projectName,
    List<SetupStepEntity> steps,
  );

  /// Returns what runs every step in order, or null without steps.
  Future<Result<StartTerminalParamsEntity?>> getSetupCommand(
    String projectName,
  );
}
