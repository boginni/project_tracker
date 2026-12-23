import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/device_entity.dart';
import '../../domain/dto/entities/run_option_entity.dart';
import '../../domain/dto/entities/run_option_entry_point_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/entities/run_settings_entity.dart';
import '../../domain/dto/entities/run_target_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_run_repository.dart';
import '../../domain/dto/entities/run_option_files_entity.dart';
import '../../domain/dto/enums/run_option_kind_enum.dart';
import '../datasources/flutter_datasource.dart';
import '../datasources/project_file_picker_datasource.dart';
import '../datasources/run_option_files_datasource.dart';
import '../formats/run_option_command_format.dart';
import '../datasources/tracker_datasource.dart';

class ProjectRunRepositoryImpl implements ProjectRunRepository {
  final TrackerDatasource trackerDatasource;
  final FlutterDatasource flutterDatasource;
  final RunOptionFilesDatasource filesDatasource;
  final ProjectFilePickerDatasource filePickerDatasource;
  final RunOptionCommandFormat commandFormat;

  const ProjectRunRepositoryImpl(
    this.trackerDatasource,
    this.flutterDatasource,
    this.filesDatasource,
    this.filePickerDatasource, {
    this.commandFormat = const RunOptionCommandFormat(),
  });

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

  @override
  Future<Result<String>> getRunDeviceOf(String projectName) async {
    try {
      final settings = await trackerDatasource.getSettings();
      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == projectName)
          .firstOrNull;

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      return Result.success(project.runDevice ?? settings.defaultDevice);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<RunOptionEntity>>> getRunOptions(
    String projectName,
  ) async {
    try {
      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == projectName)
          .firstOrNull;

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      return Result.success(
        project.runOptions ?? await _predefinedOptionsOf(project.path),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setRunOptions(
    String projectName,
    List<RunOptionEntity> runOptions,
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
          project.name == projectName
              ? project.withRunOptions(runOptions)
              : project,
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RunOptionFilesEntity>> getRunOptionFiles(
    String projectName,
  ) async {
    try {
      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == projectName)
          .firstOrNull;

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      return Result.success(await filesDatasource.filesOf(project.path));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RunTargetEntity>> runTargetOf(
    String projectName,
    RunOptionEntity option,
  ) async {
    try {
      final settings = await trackerDatasource.getSettings();
      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == projectName)
          .firstOrNull;

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final device = project.runDevice ?? settings.defaultDevice;
      final workingDirectory = option.workingDirectory.isEmpty
          ? await filesDatasource.folderHoldingOf(
              project.path,
              option.entryPoint,
              _markerNamesOf(option.kind),
            )
          : p.normalize(p.join(project.path, option.workingDirectory));
      final entryPoint = await _fileFrom(
        workingDirectory,
        project.path,
        option.entryPoint,
      );
      final envFile = await _fileFrom(
        workingDirectory,
        project.path,
        option.envFile,
      );
      final usesEnvValues =
          option.kind == RunOptionKindEnum.dart && envFile.isNotEmpty;
      final envValues = usesEnvValues
          ? commandFormat.envValuesOf(
              await filesDatasource.envTextOf(workingDirectory, envFile),
            )
          : const <String, String>{};

      return Result.success(
        RunTargetEntity(
          projectName: project.name,
          path: workingDirectory,
          device: device,
          command: commandFormat.commandOf(
            option.withFiles(entryPoint: entryPoint, envFile: envFile),
            device: device,
            envValues: envValues,
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> pickProjectFolder(
    String projectName, {
    String workingDirectory = '',
  }) async {
    try {
      final project = await _projectOf(projectName);

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final folder = await filePickerDatasource.pickFolder(
        await _startFolderOf(project.path, workingDirectory),
      );

      return Result.success(
        folder == null ? null : _fromProject(project.path, folder),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RunOptionEntryPointEntity?>> pickEntryPoint(
    String projectName,
    RunOptionKindEnum kind, {
    String workingDirectory = '',
  }) async {
    try {
      final project = await _projectOf(projectName);

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final file = await filePickerDatasource.pickFile(
        await _startFolderOf(project.path, workingDirectory),
      );

      if (file == null) {
        return const Result.success(null);
      }

      final markerNames = _markerNamesOf(kind);
      final folder = await filesDatasource.folderHoldingOf(
        project.path,
        _fromProject(project.path, file),
        markerNames,
      );

      return Result.success(
        RunOptionEntryPointEntity(
          entryPoint: _fromProject(folder, file),
          workingDirectory: _fromProject(project.path, folder),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> pickProjectFile(
    String projectName, {
    String workingDirectory = '',
  }) async {
    try {
      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == projectName)
          .firstOrNull;

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final folder = p.normalize(p.join(project.path, workingDirectory));
      final path = await filePickerDatasource.pickFile(
        await _startFolderOf(project.path, workingDirectory),
      );

      return Result.success(path == null ? null : _fromProject(folder, path));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<String> _startFolderOf(
    String projectPath,
    String workingDirectory,
  ) async {
    final folder = p.normalize(p.join(projectPath, workingDirectory));

    return await filesDatasource.folderExists(folder) ? folder : projectPath;
  }

  /// The files that mark the folder a kind's entry point runs from.
  List<String> _markerNamesOf(RunOptionKindEnum kind) {
    return switch (kind) {
      RunOptionKindEnum.flutter || RunOptionKindEnum.dart => const [
        'pubspec.yaml',
      ],
      RunOptionKindEnum.python => const [
        'pyproject.toml',
        'requirements.txt',
        'setup.py',
      ],
      RunOptionKindEnum.shell || RunOptionKindEnum.group => const <String>[],
    };
  }

  Future<TrackedProjectEntity?> _projectOf(String projectName) async {
    final projects = await trackerDatasource.getProjects();

    return projects.where((project) => project.name == projectName).firstOrNull;
  }

  /// Relative to [projectPath] (or any folder) when inside it, empty for the folder itself.
  String _fromProject(String projectPath, String path) {
    if (p.equals(projectPath, path)) return '';

    return p.isWithin(projectPath, path)
        ? p.relative(path, from: projectPath)
        : path;
  }

  /// [file] as the command sees it from [workingDirectory]: written from
  /// there, or, for options saved before it existed, from the project's folder.
  Future<String> _fileFrom(
    String workingDirectory,
    String projectPath,
    String file,
  ) async {
    if (file.isEmpty || p.isAbsolute(file)) return file;

    final fromWorkingDirectory = p.join(workingDirectory, file);
    final fromProject = p.join(projectPath, file);
    final isFromProject =
        await filesDatasource.exists(fromWorkingDirectory) == false &&
        await filesDatasource.exists(fromProject);

    return p.relative(
      isFromProject ? fromProject : fromWorkingDirectory,
      from: workingDirectory,
    );
  }

  Future<List<RunOptionEntity>> _predefinedOptionsOf(String projectPath) async {
    final isFlutter = await flutterDatasource.isFlutterProject(projectPath);
    final isDart =
        !isFlutter && await flutterDatasource.isDartProject(projectPath);

    if (!isFlutter && !isDart) {
      return const [];
    }

    final files = await filesDatasource.filesOf(projectPath);
    final envFile = files.envFiles.contains('.env') ? '.env' : '';
    final folder = isFlutter ? 'lib/' : 'bin/';
    final mainFile = isFlutter ? 'lib/main.dart' : 'bin/main.dart';
    final entryPoint = files.dartFiles.contains(mainFile)
        ? mainFile
        : files.dartFiles.where((file) => file.startsWith(folder)).firstOrNull;

    return [
      RunOptionEntity(
        name: isFlutter ? 'Flutter' : 'Dart',
        kind: isFlutter ? RunOptionKindEnum.flutter : RunOptionKindEnum.dart,
        entryPoint: entryPoint ?? '',
        envFile: envFile,
      ),
    ];
  }
}
