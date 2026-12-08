import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/project_session_entity.dart';
import '../../domain/dto/entities/project_task_entity.dart';
import '../../domain/dto/entities/project_workspace_entity.dart';
import '../../domain/dto/entities/reminder_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/enums/task_status_enum.dart';
import '../../domain/dto/params/add_reminder_params_entity.dart';
import '../../domain/dto/params/add_task_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_workspace_repository.dart';
import '../datasources/background_runner.dart';
import '../datasources/claude_datasource.dart';
import '../datasources/git_datasource.dart';
import '../datasources/project_workspace_datasource.dart';
import '../datasources/tracker_datasource.dart';

class ProjectWorkspaceRepositoryImpl implements ProjectWorkspaceRepository {
  final TrackerDatasource trackerDatasource;
  final ProjectWorkspaceDatasource workspaceDatasource;
  final GitDatasource gitDatasource;
  final ClaudeDatasource claudeDatasource;
  final BackgroundRunner backgroundRunner;

  const ProjectWorkspaceRepositoryImpl(
    this.trackerDatasource,
    this.workspaceDatasource,
    this.gitDatasource,
    this.claudeDatasource,
    this.backgroundRunner,
  );

  static const pollInterval = Duration(seconds: 3);
  static const recentSessions = 8;

  @override
  Stream<Result<ProjectWorkspaceEntity>> watchWorkspace(
    String projectName,
  ) async* {
    while (true) {
      yield await getWorkspace(projectName);
      await Future<void>.delayed(pollInterval);
    }
  }

  @override
  Future<Result<ProjectWorkspaceEntity>> getWorkspace(
    String projectName,
  ) async {
    try {
      final workspace = await _workspaceInBackground(
        backgroundRunner,
        ProjectWorkspaceRepositoryImpl(
          trackerDatasource,
          workspaceDatasource,
          gitDatasource,
          ClaudeDatasource(''),
          backgroundRunner,
        ),
        projectName,
      );

      if (workspace == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final project = workspace.project;
      final parentPidBySession = {
        for (final session in await claudeDatasource.liveSessions())
          session.sessionId: session.parentPid,
      };
      final transcripts = await claudeDatasource.projectTranscripts(
        project.path,
        limit: recentSessions,
      );

      return Result.success(
        ProjectWorkspaceEntity(
          project: project,
          goals: workspace.goals,
          goalsFilePath: workspace.goalsFilePath,
          reminders: workspace.reminders,
          tasks: workspace.tasks,
          workingTree: workspace.workingTree,
          diffs: workspace.diffs,
          sessions: [
            for (final transcript in transcripts)
              ProjectSessionEntity(
                sessionId: transcript.sessionId,
                title: [
                  transcript.aiTitle,
                  if (transcript.customTitle != '${project.name} · Claude')
                    transcript.customTitle,
                  transcript.firstPrompt,
                ].firstWhere((title) => title.isNotEmpty, orElse: () => ''),
                name: transcript.customTitle,
                firstPrompt: transcript.firstPrompt,
                lastActivityAt: transcript.lastActivityAt,
                isLive: parentPidBySession.containsKey(transcript.sessionId),
                parentPid: parentPidBySession[transcript.sessionId],
                contextTokens: transcript.contextTokens,
              ),
          ],
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<ProjectWorkspaceEntity?> _workspaceInBackground(
    BackgroundRunner runner,
    ProjectWorkspaceRepositoryImpl repository,
    String projectName,
  ) => runner.run(() => repository._workspaceWithoutSessions(projectName));

  Future<ProjectWorkspaceEntity?> _workspaceWithoutSessions(
    String projectName,
  ) async {
    final project = await _project(projectName);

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

  @override
  Future<Result<void>> saveGoals(String projectName, String goals) async {
    try {
      await workspaceDatasource.saveGoals(projectName, goals);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> addReminder(AddReminderParamsEntity params) async {
    try {
      final now = DateTime.now();
      final reminders = await workspaceDatasource.getReminders(
        params.projectName,
      );

      await workspaceDatasource.saveReminders(params.projectName, [
        ...reminders,
        ReminderEntity(
          id: now.microsecondsSinceEpoch.toString(),
          text: params.text.trim(),
          dueAt: params.dueAt,
          createdAt: now,
        ),
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setReminderDone(
    String projectName,
    String reminderId, {
    required bool isDone,
  }) async {
    try {
      final reminders = await workspaceDatasource.getReminders(projectName);

      await workspaceDatasource.saveReminders(projectName, [
        for (final reminder in reminders)
          reminder.id == reminderId
              ? ReminderEntity(
                  id: reminder.id,
                  text: reminder.text,
                  dueAt: reminder.dueAt,
                  isDone: isDone,
                  createdAt: reminder.createdAt,
                )
              : reminder,
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> deleteReminder(
    String projectName,
    String reminderId,
  ) async {
    try {
      final reminders = await workspaceDatasource.getReminders(projectName);

      await workspaceDatasource.saveReminders(
        projectName,
        reminders.where((reminder) => reminder.id != reminderId).toList(),
      );

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProjectTaskEntity>> addTask(AddTaskParamsEntity params) async {
    try {
      final tasks = await workspaceDatasource.getTasks(params.projectName);
      final number =
          tasks
              .map((task) => int.tryParse(task.id.split('-').first) ?? 0)
              .fold(0, (a, b) => a > b ? a : b) +
          1;
      final slug = params.title
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-+|-+$'), '');
      final id =
          '${number.toString().padLeft(4, '0')}'
          '${slug.isEmpty ? '' : '-${slug.length > 40 ? slug.substring(0, 40) : slug}'}';
      final now = DateTime.now();
      final task = ProjectTaskEntity(
        id: id,
        title: params.title.trim(),
        description: params.description.trim(),
        filePath: workspaceDatasource.taskFilePath(params.projectName, id),
        createdAt: now,
        updatedAt: now,
      );

      await workspaceDatasource.saveTask(params.projectName, task);

      return Result.success(task);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProjectTaskEntity>> startTask(
    String projectName,
    String taskId,
  ) async {
    return _updateTask(
      projectName,
      taskId,
      (task) => _copy(
        task,
        status: TaskStatusEnum.running,
        sessionId: workspaceDatasource.newSessionId(),
      ),
    );
  }

  @override
  Future<Result<void>> setTaskStatus(
    String projectName,
    String taskId,
    TaskStatusEnum status,
  ) async {
    return _updateTask(
      projectName,
      taskId,
      (task) => _copy(task, status: status, sessionId: task.sessionId),
    );
  }

  @override
  Future<Result<void>> deleteTask(String projectName, String taskId) async {
    try {
      await workspaceDatasource.deleteTask(projectName, taskId);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<ProjectTaskEntity>> _updateTask(
    String projectName,
    String taskId,
    ProjectTaskEntity Function(ProjectTaskEntity task) update,
  ) async {
    try {
      final tasks = await workspaceDatasource.getTasks(projectName);
      final task = tasks.where((task) => task.id == taskId).firstOrNull;

      if (task == null) {
        return Result.failure(TaskNotFoundFailure(taskId, StackTrace.current));
      }

      final updated = update(task);
      await workspaceDatasource.saveTask(projectName, updated);

      return Result.success(updated);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  ProjectTaskEntity _copy(
    ProjectTaskEntity task, {
    required TaskStatusEnum status,
    required String? sessionId,
  }) {
    return ProjectTaskEntity(
      id: task.id,
      title: task.title,
      filePath: task.filePath,
      description: task.description,
      status: status,
      sessionId: sessionId,
      summary: task.summary,
      howToTest: task.howToTest,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Future<TrackedProjectEntity?> _project(String projectName) async {
    final projects = await trackerDatasource.getProjects();

    return projects.where((project) => project.name == projectName).firstOrNull;
  }
}
