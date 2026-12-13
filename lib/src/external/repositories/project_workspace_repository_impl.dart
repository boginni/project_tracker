import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/project_session_entity.dart';
import '../../domain/dto/entities/project_task_entity.dart';
import '../../domain/dto/entities/project_workspace_entity.dart';
import '../../domain/dto/entities/reminder_entity.dart';
import '../../domain/dto/enums/task_status_enum.dart';
import '../../domain/dto/params/add_reminder_params_entity.dart';
import '../../domain/dto/params/add_task_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/project_workspace_repository.dart';
import '../datasources/claude_datasource.dart';
import '../datasources/project_workspace_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../datasources/workspace_detail_datasource.dart';
import '../formats/agent_run_format.dart';
import '../dto/models/transcript_metadata_model.dart';
import '../formats/tracker_id_format.dart';

class ProjectWorkspaceRepositoryImpl implements ProjectWorkspaceRepository {
  final TrackerDatasource trackerDatasource;
  final ProjectWorkspaceDatasource workspaceDatasource;
  final ClaudeDatasource claudeDatasource;
  final WorkspaceDetailDatasource workspaceDetailDatasource;
  final Duration pollInterval;
  final int recentSessions;

  const ProjectWorkspaceRepositoryImpl(
    this.trackerDatasource,
    this.workspaceDatasource,
    this.claudeDatasource,
    this.workspaceDetailDatasource, {
    this.pollInterval = const Duration(seconds: 3),
    this.recentSessions = 8,
  });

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
      final workspace = await workspaceDetailDatasource.getWorkspace(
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

      final agentSessionIds = await trackerDatasource.getAgentSessionIds();

      bool isAgentRun(TranscriptMetadataModel transcript) =>
          const AgentRunFormat().isAgentRun(transcript, agentSessionIds);
      final foundTranscripts = await claudeDatasource.projectTranscripts(
        project.path,
        limit: recentSessions,
        countsToLimit: (transcript) => !isAgentRun(transcript),
      );
      final transcripts = [
        ...foundTranscripts.where((t) => !isAgentRun(t)).take(recentSessions),
        ...foundTranscripts.where(isAgentRun),
      ];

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
                    const AgentRunFormat().nameWithoutPrefix(
                      transcript.customTitle,
                    ),
                  transcript.firstPrompt,
                ].firstWhere((title) => title.isNotEmpty, orElse: () => ''),
                name: const AgentRunFormat().nameWithoutPrefix(
                  transcript.customTitle,
                ),
                firstPrompt: transcript.firstPrompt,
                lastActivityAt: transcript.lastActivityAt,
                isAgentRun: isAgentRun(transcript),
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
