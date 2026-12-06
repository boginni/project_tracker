import 'package:error_handler_with_result/error_handler_with_result.dart';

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
import '../datasources/harness_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/template_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'harness_tree_builder.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final TemplateDatasource templateDatasource;
  final HarnessHistoryDatasource historyDatasource;

  const ProjectRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
    this.templateDatasource,
    this.historyDatasource,
  );

  HarnessTreeBuilder get _treeBuilder => HarnessTreeBuilder(
    trackerDatasource,
    harnessDatasource,
    historyDatasource,
  );

  static final _projectName = RegExp(r'^[a-z][a-z0-9_]*$');

  @override
  Future<Result<List<ProjectOverviewEntity>>> getProjectOverviews() async {
    try {
      final projects = await trackerDatasource.getProjects();
      final tree = await _treeBuilder.build(projects);
      final rules = await trackerDatasource.getRules();
      final reports = [
        for (final rule in rules)
          ...await trackerDatasource.getReports(rule.id),
      ];

      return Result.success([
        for (final project in projects)
          await _toOverview(
            project,
            await _treeBuilder.lineageOf(project, tree),
            rules,
            reports,
          ),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProjectDetailEntity>> getProjectDetail(String name) async {
    try {
      final projects = await trackerDatasource.getProjects();
      final matches = projects.where((project) => project.name == name);

      if (matches.isEmpty) {
        return Result.failure(
          ProjectNotFoundFailure(name, StackTrace.current),
        );
      }

      final project = matches.first;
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

      return Result.success(
        ProjectDetailEntity(
          project: project,
          harness: await harnessDatasource.getHarness(project.path),
          rules: statuses,
          lineage: lineage,
          tree: tree,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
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
      pendingRules: rules
          .where(
            (rule) =>
                !reportedRules.contains(rule.id) &&
                _applies(rule, project, lineage),
          )
          .length,
    );
  }
}
