import 'package:feature_git/feature_git.dart';

import 'secret_files_datasource.dart';
import '../../domain/dto/entities/project_activity_entity.dart';
import 'incoming_commits_datasource.dart';
import 'isolate_datasource.dart';
import 'project_activity_datasource.dart';
import 'tracker_datasource.dart';

/// A project's workspace, without Claude's sessions.
class ActivityDetailDatasource {
  const ActivityDetailDatasource(
    this.trackerDatasource,
    this.workspaceDatasource,
    this.gitDatasource,
    this.incomingCommitsDatasource,
    this.secretFilesDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final ProjectActivityDatasource workspaceDatasource;
  final GitDatasource gitDatasource;
  final IncomingCommitsDatasource incomingCommitsDatasource;
  final SecretFilesDatasource secretFilesDatasource;
  final IsolateDatasource isolateDatasource;

  Future<ProjectActivityEntity?> getWorkspace(String projectName) =>
      isolateDatasource.run(() => _readWorkspace(projectName));

  Future<ProjectActivityEntity?> _readWorkspace(
    String projectName,
  ) async {
    final project = await trackerDatasource.getProject(projectName);

    if (project == null) {
      return null;
    }

    final workingTree = await gitDatasource.workingTree(project.path);
    final tasks = await workspaceDatasource.getTasks(projectName);
    final hasUpstream = workingTree?.hasUpstream ?? false;

    return ProjectActivityEntity(
      project: project,
      secretPaths: await secretFilesDatasource.listPaths(project.path),
      goals: await workspaceDatasource.getGoals(projectName),
      goalsFilePath: workspaceDatasource.goalsFilePath(projectName),
      reminders: await workspaceDatasource.getReminders(projectName),
      tasks: tasks.reversed.toList(),
      workingTree: workingTree,
      diffs: workingTree == null || workingTree.files.isEmpty
          ? const []
          : await gitDatasource.diff(project.path),
      localCommits: workingTree == null
          ? const []
          : await gitDatasource.unpushedCommits(
              project.path,
              hasUpstream: hasUpstream,
            ),
      localCommitCount: workingTree == null
          ? 0
          : await gitDatasource.unpushedCommitCount(
              project.path,
              hasUpstream: hasUpstream,
            ),
      remoteCommits: workingTree == null || workingTree.behind == 0
          ? const []
          : await incomingCommitsDatasource.incomingCommits(project.path),
    );
  }
}
