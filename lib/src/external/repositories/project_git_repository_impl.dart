import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/git_action_result_entity.dart';
import '../../domain/dto/entities/project_changes_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/repositories/project_git_repository.dart';
import '../datasources/git_datasource.dart';
import '../datasources/tracker_datasource.dart';

class ProjectGitRepositoryImpl implements ProjectGitRepository {
  final TrackerDatasource trackerDatasource;
  final GitDatasource gitDatasource;

  const ProjectGitRepositoryImpl(this.trackerDatasource, this.gitDatasource);

  @override
  Future<Result<List<GitActionResultEntity>>> fetch(
    List<String> projectNames,
  ) async {
    try {
      final projects = await _projects(projectNames);

      return Result.success(
        await Future.wait([
          for (final project in projects)
            _run(project, () => gitDatasource.fetch(project.path)),
        ]),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<ProjectChangesEntity>>> getChanges(
    List<String> projectNames,
  ) async {
    try {
      final projects = await _projects(projectNames);

      return Result.success([
        for (final project in projects) await _changes(project),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<GitActionResultEntity>>> commitAll(
    Map<String, String> messageByProject,
  ) async {
    try {
      final projects = await _projects(messageByProject.keys.toList());
      final results = <GitActionResultEntity>[];

      for (final project in projects) {
        final message = messageByProject[project.name]?.trim() ?? '';

        if (message.isNotEmpty) {
          results.add(
            await _run(
              project,
              () => gitDatasource.commitAll(project.path, message),
            ),
          );
        }
      }

      return Result.success(results);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<ProjectChangesEntity> _changes(TrackedProjectEntity project) async {
    final workingTree = await gitDatasource.workingTree(project.path);

    if (workingTree == null) {
      return ProjectChangesEntity(project: project);
    }

    return ProjectChangesEntity(
      project: project,
      workingTree: workingTree,
      diffs: await gitDatasource.diff(project.path),
      untrackedPaths: [
        for (final file in workingTree.files)
          if (file.isUntracked) file.path,
      ],
    );
  }

  Future<GitActionResultEntity> _run(
    TrackedProjectEntity project,
    Future<String> Function() action,
  ) async {
    try {
      return GitActionResultEntity(
        projectName: project.name,
        isSuccess: true,
        output: await action(),
      );
    } catch (e) {
      return GitActionResultEntity(
        projectName: project.name,
        isSuccess: false,
        output: e.toString(),
      );
    }
  }

  Future<List<TrackedProjectEntity>> _projects(List<String> names) async {
    final projects = await trackerDatasource.getProjects();

    return [
      for (final name in names)
        ?projects.where((project) => project.name == name).firstOrNull,
    ];
  }
}
