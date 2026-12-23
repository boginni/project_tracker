import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../domain/dto/entities/project_detail_entity.dart';
import '../../domain/dto/entities/project_group_detail_entity.dart';
import '../../domain/dto/entities/project_identity_entity.dart';
import '../../domain/dto/entities/project_overview_entity.dart';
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
import '../datasources/harness_tree_datasource.dart';
import '../datasources/project_overview_datasource.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final TemplateDatasource templateDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final AgentAdapter agent;
  final HarnessTreeDatasource treeDatasource;
  final ProjectOverviewDatasource overviewDatasource;
  final Duration pollInterval;

  const ProjectRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
    this.templateDatasource,
    this.historyDatasource,
    this.agent,
    this.treeDatasource,
    this.overviewDatasource, {
    this.pollInterval = const Duration(seconds: 5),
  });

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
      final liveResult = await agent.sessions?.liveSessions();

      if (liveResult != null && liveResult.isFailure) {
        liveResult.failure.throwError();
      }

      final sessionDirectories = [
        for (final session
            in liveResult?.success ?? const <LiveAgentSessionEntity>[])
          session.workingDirectory,
      ];

      return Result.success(
        await overviewDatasource.getOverviews(sessionDirectories),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<ProjectIdentityEntity>>> getProjectIdentities() async {
    try {
      return Result.success(await overviewDatasource.getIdentities());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<ProjectIdentityEntity>>> getGroupIdentities() async {
    try {
      final groups = await trackerDatasource.getGroups();
      final projects = await trackerDatasource.getProjects();

      return Result.success([
        for (final group in groups)
          if (_memberPathsOf(group.id, projects) case final paths
              when paths.isNotEmpty)
            ProjectIdentityEntity(
              name: group.name,
              path: group.directory,
              memberPaths: paths,
            ),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProjectGroupDetailEntity?>> getGroupDetail(
    String groupId,
  ) async {
    try {
      final group = (await trackerDatasource.getGroups())
          .where((group) => group.id == groupId)
          .firstOrNull;

      if (group == null) {
        return const Result.success(null);
      }

      final projects = await trackerDatasource.getProjects();
      final memberPaths = _memberPathsOf(groupId, projects).toSet();
      final identities = await overviewDatasource.getIdentities();

      return Result.success(
        ProjectGroupDetailEntity(
          group: group,
          members: [
            for (final identity in identities)
              if (memberPaths.contains(identity.path)) identity,
          ],
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  List<String> _memberPathsOf(
    String groupId,
    List<TrackedProjectEntity> projects,
  ) => [
    for (final project in projects)
      if (project.groupId == groupId) project.path,
  ];

  @override
  Future<Result<ProjectDetailEntity>> getProjectDetail(String name) async {
    try {
      final detail = await overviewDatasource.getDetail(name);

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

  @override
  Future<Result<TrackedProjectEntity>> addProject(
    AddProjectParamsEntity params,
  ) async {
    try {
      final folder = await harnessDatasource.resolveProjectFolder(params.path);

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

      if (RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) == false) {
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

      final tree = await treeDatasource.getTree(projects);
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

      if (projects.any((project) => project.name == params.projectName) ==
          false) {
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
}
