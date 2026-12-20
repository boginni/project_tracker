import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/device_entity.dart';
import '../../domain/dto/entities/run_settings_entity.dart';
import '../../domain/dto/entities/run_target_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_run_repository.dart';
import '../datasources/flutter_datasource.dart';
import '../datasources/tracker_datasource.dart';

class ProjectRunRepositoryImpl implements ProjectRunRepository {
  final TrackerDatasource trackerDatasource;
  final FlutterDatasource flutterDatasource;

  const ProjectRunRepositoryImpl(
    this.trackerDatasource,
    this.flutterDatasource,
  );

  @override
  Future<Result<RunSettingsEntity>> getSettings() async {
    try {
      return Result.success(await trackerDatasource.getSettings());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setDefaultDevice(String device) async {
    try {
      await trackerDatasource.saveSettings(
        RunSettingsEntity(defaultDevice: device),
      );

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setProjectDevice(
    String projectName,
    String? device,
  ) async {
    try {
      final projects = await trackerDatasource.getProjects();

      if (projects.any((project) => project.name == projectName) == false) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      await trackerDatasource.saveProjects([
        for (final project in projects)
          project.name == projectName ? project.withRunDevice(device) : project,
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<DeviceEntity>>> getDevices() async {
    try {
      return Result.success(await flutterDatasource.devices());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<RunTargetEntity>>> runTargets(
    List<String> projectNames,
  ) async {
    try {
      final settings = await trackerDatasource.getSettings();
      final projects = await trackerDatasource.getProjects();

      return Result.success([
        for (final name in projectNames)
          if (projects.where((project) => project.name == name).firstOrNull
              case final project?
              when await flutterDatasource.isFlutterProject(project.path))
            RunTargetEntity(
              projectName: project.name,
              path: project.path,
              device: project.runDevice ?? settings.defaultDevice,
              command: [
                'flutter run -d',
                "'${(project.runDevice ?? settings.defaultDevice).replaceAll("'", '')}'",
                if (await flutterDatasource.hasEnvFile(project.path))
                  '--dart-define-from-file=.env',
              ].join(' '),
            ),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
