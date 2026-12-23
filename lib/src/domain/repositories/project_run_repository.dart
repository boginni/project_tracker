import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/device_entity.dart';
import '../dto/entities/run_option_entity.dart';
import '../dto/entities/run_option_entry_point_entity.dart';
import '../dto/enums/run_option_kind_enum.dart';
import '../dto/entities/run_option_files_entity.dart';
import '../dto/entities/run_settings_entity.dart';
import '../dto/entities/run_target_entity.dart';

abstract interface class ProjectRunRepository {
  Future<Result<RunSettingsEntity>> getSettings();

  Future<Result<void>> setDefaultDevice(String device);

  Future<Result<void>> setProjectDevice(String projectName, String? device);

  Future<Result<List<DeviceEntity>>> getDevices();

  /// The device [projectName] runs on: its own, or the default one.
  Future<Result<String>> getRunDeviceOf(String projectName);

  Future<Result<List<RunTargetEntity>>> runTargets(List<String> projectNames);

  Future<Result<List<RunOptionEntity>>> getRunOptions(String projectName);

  Future<Result<void>> setRunOptions(
    String projectName,
    List<RunOptionEntity> runOptions,
  );

  Future<Result<RunOptionFilesEntity>> getRunOptionFiles(String projectName);

  /// Relative to [workingDirectory] (from the project's folder) when the
  /// picked file is inside it.
  Future<Result<String?>> pickProjectFile(
    String projectName, {
    String workingDirectory = '',
  });

  /// Opens in [workingDirectory] (from the project's folder) when it exists.
  Future<Result<String?>> pickProjectFolder(
    String projectName, {
    String workingDirectory = '',
  });

  /// The file picked, from the folder to run it from: the closest one holding
  /// its `pubspec.yaml` (Dart, Flutter) or `pyproject.toml` / `requirements.txt`
  /// (Python), else the project's folder.
  Future<Result<RunOptionEntryPointEntity?>> pickEntryPoint(
    String projectName,
    RunOptionKindEnum kind, {
    String workingDirectory = '',
  });

  /// The command [option] runs in the project's folder.
  Future<Result<RunTargetEntity>> runTargetOf(
    String projectName,
    RunOptionEntity option,
  );
}
