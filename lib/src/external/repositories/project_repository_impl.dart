import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/base_comparison_entity.dart';
import '../../domain/dto/entities/harness_preview_entity.dart';
import '../../domain/dto/entities/harness_rule_entity.dart';
import '../../domain/dto/entities/project_detail_entity.dart';
import '../../domain/dto/entities/project_lineage_entity.dart';
import '../../domain/dto/entities/project_overview_entity.dart';
import '../../domain/dto/entities/project_rule_status_entity.dart';
import '../../domain/dto/entities/rule_report_entity.dart';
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
    final rules = await trackerDatasource.getRules();
    final reports = [
      for (final rule in rules) ...await trackerDatasource.getReports(rule.id),
    ];

    return [
      for (final project in projects)
        await _toOverview(
          project,
          await _treeBuilder.lineageOf(project, tree),
          rules,
          reports,
          sessionDirectories,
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
    final rules = await trackerDatasource.getRules();
    final statuses = <ProjectRuleStatusEntity>[];

    for (final rule in rules) {
      final reports = await trackerDatasource.getReports(rule.id);
      final report = reports
          .where((report) => report.projectName == name)
          .firstOrNull;

      if (report != null || _applies(rule, project, lineage)) {
        statuses.add(ProjectRuleStatusEntity(rule: rule, report: report));
      }
    }

    final projectFiles = harnessDatasource.harnessFilesByRelativePath(
      project.path,
    );

    return ProjectDetailEntity(
      project: project,
      harness: await harnessDatasource.getHarness(project.path),
      rules: statuses,
      lineage: lineage,
      tree: tree,
      baseComparison: await _baseComparison(lineage, projectFiles),
      preview: await _preview(project.name, projectFiles),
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

  bool _applies(
    HarnessRuleEntity rule,
    TrackedProjectEntity project,
    ProjectLineageEntity lineage,
  ) {
    return rule.appliesTo(
      setupId: lineage.setup?.id,
      groupId: lineage.group?.id,
    );
  }

  Future<ProjectOverviewEntity> _toOverview(
    TrackedProjectEntity project,
    ProjectLineageEntity lineage,
    List<HarnessRuleEntity> rules,
    List<RuleReportEntity> reports,
    List<String> sessionDirectories,
  ) async {
    final projectReports = reports
        .where((report) => report.projectName == project.name)
        .toList();
    final reportedRules = {for (final report in projectReports) report.ruleId};

    return ProjectOverviewEntity(
      project: project,
      harness: await harnessDatasource.getHarness(project.path),
      reports: projectReports,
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
      pendingRules: rules
          .where(
            (rule) =>
                !reportedRules.contains(rule.id) &&
                _applies(rule, project, lineage),
          )
          .length,
    );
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
