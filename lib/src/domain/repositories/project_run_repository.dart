import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/device_entity.dart';
import '../dto/entities/run_settings_entity.dart';
import '../dto/entities/run_target_entity.dart';

abstract interface class ProjectRunRepository {
  Future<Result<RunSettingsEntity>> getSettings();

  Future<Result<void>> setDefaultDevice(String device);

  Future<Result<void>> setProjectDevice(String projectName, String? device);

  Future<Result<List<DeviceEntity>>> getDevices();

  Future<Result<List<RunTargetEntity>>> runTargets(List<String> projectNames);
}
