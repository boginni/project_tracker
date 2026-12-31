import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/setup_step_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_setup_repository.dart';
import '../datasources/setup_defaults_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../formats/setup_command_format.dart';

class ProjectSetupRepositoryImpl implements ProjectSetupRepository {
  const ProjectSetupRepositoryImpl(
    this.trackerDatasource,
    this.defaultsDatasource, {
    this.commandFormat = const SetupCommandFormat(),
  });

  final TrackerDatasource trackerDatasource;
  final SetupDefaultsDatasource defaultsDatasource;
  final SetupCommandFormat commandFormat;

  @override
  Future<Result<List<SetupStepEntity>>> getSteps(String projectName) async {
    try {
      final project = await _projectOf(projectName);

      return Result.success(await _stepsOf(project));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<SetupStepEntity>>> getDefaultSteps(
    String projectName,
  ) async {
    try {
      final project = await _projectOf(projectName);

      return Result.success(await defaultsDatasource.stepsOf(project.path));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setSteps(
    String projectName,
    List<SetupStepEntity> steps,
  ) async {
    try {
      final project = await _projectOf(projectName);
      final defaultSteps = await defaultsDatasource.stepsOf(project.path);
      final hasSameLength = steps.length == defaultSteps.length;
      final isDefault =
          hasSameLength &&
          steps.indexed.every((entry) {
            final (index, step) = entry;

            return step.isSameAs(defaultSteps[index]);
          });
      final projects = await trackerDatasource.getProjects();

      await trackerDatasource.saveProjects([
        for (final saved in projects)
          saved.name == projectName
              ? saved.withSetupSteps(isDefault ? null : steps)
              : saved,
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<StartTerminalParamsEntity?>> getSetupCommand(
    String projectName,
  ) async {
    try {
      final project = await _projectOf(projectName);
      final steps = await _stepsOf(project);

      if (steps.isEmpty) {
        return const Result.success(null);
      }

      return Result.success(
        StartTerminalParamsEntity(
          workingDirectory: project.path,
          initialCommand: commandFormat.commandOf(steps),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<List<SetupStepEntity>> _stepsOf(TrackedProjectEntity project) async =>
      project.setupSteps ?? await defaultsDatasource.stepsOf(project.path);

  Future<TrackedProjectEntity> _projectOf(String projectName) async {
    final projects = await trackerDatasource.getProjects();

    return projects.firstWhere(
      (project) => project.name == projectName,
      orElse: () =>
          throw ProjectNotFoundFailure(projectName, StackTrace.current),
    );
  }
}
