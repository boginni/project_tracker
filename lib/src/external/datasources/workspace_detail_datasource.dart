import 'package:feature_git/feature_git.dart';

import '../../domain/dto/entities/project_workspace_entity.dart';
import 'isolate_datasource.dart';
import 'project_workspace_datasource.dart';
import 'tracker_datasource.dart';

/// A project's workspace, without Claude's sessions.
class WorkspaceDetailDatasource {
  const WorkspaceDetailDatasource(
    this.trackerDatasource,
    this.workspaceDatasource,
    this.gitDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final ProjectWorkspaceDatasource workspaceDatasource;
  final GitDatasource gitDatasource;
  final IsolateDatasource isolateDatasource;

  Future<ProjectWorkspaceEntity?> getWorkspace(String projectName) =>
      isolateDatasource.run(() => _readWorkspace(projectName));

  Future<ProjectWorkspaceEntity?> _readWorkspace(
    String projectName,
  ) async {
    final project = await trackerDatasource.getProject(projectName);

    if (project == null) {
      return null;
    }

    final workingTree = await gitDatasource.workingTree(project.path);
    final tasks = await workspaceDatasource.getTasks(projectName);

    return ProjectWorkspaceEntity(
      project: project,
      goals: await workspaceDatasource.getGoals(projectName),
      goalsFilePath: workspaceDatasource.goalsFilePath(projectName),
      reminders: await workspaceDatasource.getReminders(projectName),
      tasks: tasks.reversed.toList(),
      workingTree: workingTree,
      diffs: workingTree == null || workingTree.files.isEmpty
          ? const []
          : await gitDatasource.diff(project.path),
    );
  }
}
