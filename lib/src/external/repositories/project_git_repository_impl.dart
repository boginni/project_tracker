import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/git_action_result_entity.dart';
import '../../domain/dto/entities/project_changes_entity.dart';
import '../../domain/repositories/project_git_repository.dart';
import '../datasources/git_datasource.dart';
import '../datasources/project_changes_datasource.dart';

class ProjectGitRepositoryImpl implements ProjectGitRepository {
  final GitDatasource gitDatasource;
  final ProjectChangesDatasource changesDatasource;

  const ProjectGitRepositoryImpl(
    this.gitDatasource,
    this.changesDatasource,
  );

  @override
  Future<Result<List<GitActionResultEntity>>> fetch(
    List<String> projectNames,
  ) async {
    try {
      final projects = await changesDatasource.getProjects(projectNames);

      return Result.success(
        await Future.wait([
          for (final project in projects)
            changesDatasource.runAction(
              project,
              () => gitDatasource.fetch(project.path),
            ),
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
      return Result.success(
        await changesDatasource.getChanges(projectNames),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<GitActionResultEntity>>> commitAll(
    Map<String, String> messageByProject,
  ) async {
    try {
      final projects = await changesDatasource.getProjects(
        messageByProject.keys.toList(),
      );
      final results = <GitActionResultEntity>[];

      for (final project in projects) {
        final message = messageByProject[project.name]?.trim() ?? '';

        if (message.isNotEmpty) {
          results.add(
            await changesDatasource.runAction(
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
}
