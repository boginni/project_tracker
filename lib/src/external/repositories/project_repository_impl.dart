import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/base_comparison_entity.dart';
import '../../domain/dto/entities/harness_preview_entity.dart';
import '../../domain/dto/entities/project_detail_entity.dart';
import '../../domain/dto/entities/project_lineage_entity.dart';
import '../../domain/dto/entities/project_overview_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/params/add_project_params_entity.dart';
import '../../domain/dto/params/create_project_params_entity.dart';
import '../../domain/dto/params/set_project_parent_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/background_runner.dart';
import '../datasources/claude_datasource.dart';
import '../datasources/flutter_datasource.dart';
import '../datasources/git_datasource.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/harness_preview_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/template_datasource.dart';
import '../datasources/project_icon_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'base_comparison_builder.dart';
import 'harness_tree_builder.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final TemplateDatasource templateDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final GitDatasource gitDatasource;
  final ClaudeDatasource claudeDatasource;
  final FlutterDatasource flutterDatasource;
  final HarnessPreviewDatasource previewDatasource;
  final ProjectIconDatasource iconDatasource;
  final BackgroundRunner backgroundRunner;

  const ProjectRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
    this.templateDatasource,
    this.historyDatasource,
    this.gitDatasource,
    this.claudeDatasource,
    this.flutterDatasource,
    this.previewDatasource,
    this.iconDatasource,
    this.backgroundRunner,
  );

  static const pollInterval = Duration(seconds: 5);

  HarnessTreeBuilder get _treeBuilder => HarnessTreeBuilder(
    trackerDatasource,
    harnessDatasource,
    historyDatasource,
  );

  static final _projectName = RegExp(r'^[a-z][a-z0-9_]*$');

  @override
  Stream<Result<List<ProjectOverviewEntity>>> watchOverviews() async* {
    while (true) {
      yield await getProjectOverviews();
      await Future<void>.delayed(pollInterval);
    }
  }

  @override
  Future<Result<List<ProjectOverviewEntity>>> getProjectOverviews() async {
    try {
      final sessionDirectories = [
        for (final session in await claudeDatasource.liveSessions())
          session.workingDirectory,
      ];

      return Result.success(
        await _overviewsInBackground(
          backgroundRunner,
          _isolateCopy,
          sessionDirectories,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  ProjectRepositoryImpl get _isolateCopy => ProjectRepositoryImpl(
    trackerDatasource,
    harnessDatasource,
    templateDatasource,
    historyDatasource,
    gitDatasource,
    ClaudeDatasource(''),
    flutterDatasource,
    previewDatasource,
    iconDatasource,
    backgroundRunner,
  );

  static Future<List<ProjectOverviewEntity>> _overviewsInBackground(
    BackgroundRunner runner,
    ProjectRepositoryImpl repository,
    List<String> sessionDirectories,
  ) => runner.run(() => repository._overviews(sessionDirectories));

  static Future<ProjectDetailEntity?> _detailInBackground(
    BackgroundRunner runner,
    ProjectRepositoryImpl repository,
    String name,
  ) => runner.run(() => repository._detail(name));

  Future<List<ProjectOverviewEntity>> _overviews(
    List<String> sessionDirectories,
  ) async {
    final projects = await trackerDatasource.getProjects();
    final tree = await _treeBuilder.build(projects);
    final iconDirectories = await _iconComparisonDirectories(projects);

    return [
      for (final project in projects)
        await _toOverview(
          project,
          await _treeBuilder.lineageOf(project, tree),
          sessionDirectories,
          iconDirectories,
        ),
    ];
  }

  @override
  Future<Result<ProjectDetailEntity>> getProjectDetail(String name) async {
    try {
      final detail = await _detailInBackground(
        backgroundRunner,
        _isolateCopy,
        name,
      );

      if (detail == null) {
        return Result.failure(
          ProjectNotFoundFailure(name, StackTrace.current),
        );
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<ProjectDetailEntity?> _detail(String name) async {
    final projects = await trackerDatasource.getProjects();
    final project = projects
        .where((project) => project.name == name)
        .firstOrNull;

    if (project == null) {
      return null;
    }

    final tree = await _treeBuilder.build(projects);
    final lineage = await _treeBuilder.lineageOf(project, tree);
    final projectFiles = harnessDatasource.harnessFilesByRelativePath(
      project.path,
    );

    return ProjectDetailEntity(
      project: project,
      harness: await harnessDatasource.getHarness(project.path),
      lineage: lineage,
      tree: tree,
      baseComparison: await _baseComparison(lineage, projectFiles),
      preview: await _preview(project.name, projectFiles),
      icon: await _icon(project.path, [
        for (final directory in await _iconComparisonDirectories(projects))
          if (directory != project.path) directory,
      ]),
    );
  }

  @override
  Future<Result<TrackedProjectEntity>> addProject(
    AddProjectParamsEntity params,
  ) async {
    try {
      final folder = harnessDatasource.resolveProjectFolder(params.path);

      if (folder == null) {
        return Result.failure(
          ProjectFolderNotFoundFailure(params.path, StackTrace.current),
        );
      }

      final name = harnessDatasource.projectName(folder);
      final projects = await trackerDatasource.getProjects();

      final isTracked = projects.any(
        (project) => project.name == name || project.path == folder,
      );

      if (isTracked) {
        return Result.failure(
          ProjectAlreadyTrackedFailure(name, StackTrace.current),
        );
      }

      final project = TrackedProjectEntity(
        name: name,
        path: folder,
        addedAt: DateTime.now(),
      );

      await trackerDatasource.saveProjects([...projects, project]);

      return Result.success(project);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<TrackedProjectEntity>> createProject(
    CreateProjectParamsEntity params,
  ) async {
    try {
      final name = params.name.trim();

      if (!_projectName.hasMatch(name)) {
        return Result.failure(
          InvalidProjectNameFailure(name, StackTrace.current),
        );
      }

      final projects = await trackerDatasource.getProjects();

      if (projects.any((project) => project.name == name)) {
        return Result.failure(
          ProjectAlreadyTrackedFailure(name, StackTrace.current),
        );
      }

      final tree = await _treeBuilder.build(projects);
      final group = tree.groupNodeById(params.groupId)?.group;

      if (params.groupId != null && group == null) {
        return Result.failure(
          GroupNotFoundFailure(params.groupId ?? '', StackTrace.current),
        );
      }

      final setupId = group?.setupId ?? params.setupId;
      final setup = tree.setupById(setupId);

      if (setup == null) {
        return Result.failure(
          SetupNotFoundFailure(setupId ?? '', StackTrace.current),
        );
      }

      final path = await templateDatasource.createFromTemplate(
        templateDirectory: setup.templateDirectory,
        name: name,
        extraClaudeMdPath: group?.claudeMdPath,
      );

      final project = TrackedProjectEntity(
        name: name,
        path: path,
        addedAt: DateTime.now(),
        setupId: group == null ? setup.id : null,
        groupId: group?.id,
        harnessVersion: await historyDatasource.head(),
      );

      await trackerDatasource.saveProjects([...projects, project]);

      return Result.success(project);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setProjectParent(
    SetProjectParentParamsEntity params,
  ) async {
    try {
      final projects = await trackerDatasource.getProjects();

      if (!projects.any((project) => project.name == params.projectName)) {
        return Result.failure(
          ProjectNotFoundFailure(params.projectName, StackTrace.current),
        );
      }

      await trackerDatasource.saveProjects([
        for (final project in projects)
          if (project.name == params.projectName)
            project.withParent(
              setupId: params.groupId == null ? params.setupId : null,
              groupId: params.groupId,
            )
          else
            project,
      ]);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> removeProject(String name) async {
    try {
      final projects = await trackerDatasource.getProjects();

      await trackerDatasource.saveProjects([
        for (final project in projects)
          if (project.name != name) project,
      ]);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<ProjectOverviewEntity> _toOverview(
    TrackedProjectEntity project,
    ProjectLineageEntity lineage,
    List<String> sessionDirectories,
    List<String> iconDirectories,
  ) async {
    return ProjectOverviewEntity(
      project: project,
      harness: await harnessDatasource.getHarness(project.path),
      lineage: lineage,
      workingTree: await gitDatasource.workingTree(project.path),
      liveAgents: sessionDirectories
          .where(
            (directory) =>
                directory == project.path ||
                directory.startsWith('${project.path}/'),
          )
          .length,
      isFlutterProject: flutterDatasource.isFlutterProject(project.path),
      icon: await _icon(project.path, [
        for (final directory in iconDirectories)
          if (directory != project.path) directory,
      ]),
    );
  }

  Future<Uint8List?> _icon(
    String projectPath,
    List<String> otherDirectories,
  ) async {
    for (final relative in await iconDatasource.iconCandidates(projectPath)) {
      final isStock = await _isSharedWithAnother(
        projectPath,
        relative,
        otherDirectories,
      );

      if (!isStock) {
        return iconDatasource.readIcon(projectPath, relative);
      }
    }

    return null;
  }

  Future<bool> _isSharedWithAnother(
    String projectPath,
    String relative,
    List<String> otherDirectories,
  ) async {
    final size = await iconDatasource.iconSize(projectPath, relative);
    Uint8List? bytes;

    for (final other in otherDirectories) {
      final hasSameSize =
          await iconDatasource.iconSize(other, relative) == size;

      if (!hasSameSize) {
        continue;
      }

      bytes ??= await iconDatasource.readIcon(projectPath, relative);

      if (_sameBytes(bytes, await iconDatasource.readIcon(other, relative))) {
        return true;
      }
    }

    return false;
  }

  Future<List<String>> _iconComparisonDirectories(
    List<TrackedProjectEntity> projects,
  ) async => [
    for (final project in projects) project.path,
    for (final setup in await trackerDatasource.getSetups())
      setup.templateDirectory,
  ];

  static bool _sameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) {
      return false;
    }

    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) {
        return false;
      }
    }

    return true;
  }

  Future<BaseComparisonEntity?> _baseComparison(
    ProjectLineageEntity lineage,
    Map<String, String> projectFiles,
  ) async {
    final setup = lineage.setup;

    if (setup == null) {
      return null;
    }

    return BaseComparisonEntity(
      baseName: setup.name,
      baseDirectory: setup.templateDirectory,
      differences: await BaseComparisonBuilder(gitDatasource).compare(
        fromByRelativePath: harnessDatasource.harnessFilesByRelativePath(
          setup.templateDirectory,
        ),
        toByRelativePath: projectFiles,
      ),
    );
  }

  Future<HarnessPreviewEntity?> _preview(
    String projectName,
    Map<String, String> projectFiles,
  ) async {
    final status = await previewDatasource.status(projectName);

    if (status == null) {
      return null;
    }

    final (previewStatus, summary, updatedAt) = status;
    final previewFiles = previewDatasource.previewFiles(projectName);

    return HarnessPreviewEntity(
      status: previewStatus,
      summary: summary,
      updatedAt: updatedAt,
      directory: previewDatasource.previewDirectory(projectName),
      changes: await BaseComparisonBuilder(gitDatasource).compare(
        fromByRelativePath: {
          for (final path in previewFiles.keys) path: ?projectFiles[path],
        },
        toByRelativePath: previewFiles,
      ),
    );
  }
}
