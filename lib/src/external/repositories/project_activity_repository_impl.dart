import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/project_session_entity.dart';
import '../../domain/dto/entities/project_task_entity.dart';
import '../../domain/dto/entities/project_activity_entity.dart';
import '../../domain/dto/entities/reminder_entity.dart';
import '../../domain/dto/enums/task_status_enum.dart';
import '../../domain/dto/params/add_reminder_params_entity.dart';
import '../../domain/dto/params/add_task_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_activity_repository.dart';
import '../datasources/project_activity_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../datasources/activity_detail_datasource.dart';
import '../datasources/project_sessions_datasource.dart';
import '../formats/tracker_id_format.dart';

class ProjectActivityRepositoryImpl implements ProjectActivityRepository {
  final TrackerDatasource trackerDatasource;
  final ProjectActivityDatasource workspaceDatasource;
  final ActivityDetailDatasource activityDetailDatasource;
  final ProjectSessionsDatasource sessionsDatasource;
  final Duration pollInterval;

  const ProjectActivityRepositoryImpl(
    this.trackerDatasource,
    this.workspaceDatasource,
    this.activityDetailDatasource,
    this.sessionsDatasource, {
    this.pollInterval = const Duration(seconds: 3),
  });

  @override
  Stream<Result<ProjectActivityEntity>> watchWorkspace(
    String projectName,
  ) async* {
    while (true) {
      yield await getWorkspace(projectName);
      await Future<void>.delayed(pollInterval);
    }
  }

  @override
  Future<Result<ProjectActivityEntity>> getWorkspace(
    String projectName,
  ) async {
    try {
      final workspace = await activityDetailDatasource.getWorkspace(
        projectName,
      );

      if (workspace == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final project = workspace.project;
      final sessions = await sessionsDatasource.sessionsOf(
        project.name,
        project.path,
      );

      return Result.success(
        ProjectActivityEntity(
          project: project,
          goals: workspace.goals,
          goalsFilePath: workspace.goalsFilePath,
          reminders: workspace.reminders,
          tasks: workspace.tasks,
          workingTree: workspace.workingTree,
          diffs: workspace.diffs,
          localCommits: workspace.localCommits,
          localCommitCount: workspace.localCommitCount,
          remoteCommits: workspace.remoteCommits,
          sessions: sessions,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<ProjectSessionEntity>>> getConversations(
    String projectName,
    String projectPath,
  ) async {
    try {
      final sessions = await sessionsDatasource.sessionsOf(
        projectName,
        projectPath,
      );

      return Result.success([
        for (final session in sessions)
          if (session.isAgentRun == false) session,
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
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
      final id = const TrackerIdFormat().next(
        [for (final task in tasks) task.id],
        const TrackerIdFormat().slug(params.title, fallback: '', longest: 40),
      );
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
    try {
      final tasks = await workspaceDatasource.getTasks(projectName);
      final task = tasks.where((task) => task.id == taskId).firstOrNull;

      if (task == null) {
        return Result.failure(TaskNotFoundFailure(taskId, StackTrace.current));
      }

      final startedTask = task.withStatus(
        TaskStatusEnum.running,
        sessionId: workspaceDatasource.newSessionId(),
      );

      await workspaceDatasource.saveTask(projectName, startedTask);

      return Result.success(startedTask);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setTaskStatus(
    String projectName,
    String taskId,
    TaskStatusEnum status,
  ) async {
    try {
      final tasks = await workspaceDatasource.getTasks(projectName);
      final task = tasks.where((task) => task.id == taskId).firstOrNull;

      if (task == null) {
        return Result.failure(TaskNotFoundFailure(taskId, StackTrace.current));
      }

      await workspaceDatasource.saveTask(
        projectName,
        task.withStatus(status, sessionId: task.sessionId),
      );

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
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
}
