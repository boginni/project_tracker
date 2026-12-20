import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/story_detail_entity.dart';
import '../../domain/dto/entities/workspace_agent_entity.dart';
import '../../domain/dto/entities/workspace_board_entity.dart';
import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/entities/workspace_story_entity.dart';
import '../../domain/dto/enums/story_stage_enum.dart';
import '../../domain/dto/enums/workspace_task_status_enum.dart';
import '../../domain/dto/params/add_story_params_entity.dart';
import '../../domain/dto/params/story_params_entity.dart';
import '../../domain/dto/params/task_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/agent_session_datasource.dart';
import '../datasources/workspace_board_datasource.dart';
import '../datasources/workspace_datasource.dart';
import '../dto/models/workspace_story_model.dart';
import '../dto/models/workspace_task_model.dart';
import '../formats/workspace_brief_format.dart';

/// How many developers of one workspace run at once.
const maxRunningTasks = 3;

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  final WorkspaceDatasource workspaceDatasource;
  final WorkspaceBoardDatasource boardDatasource;
  final AgentSessionDatasource sessionDatasource;

  const WorkspaceRepositoryImpl(
    this.workspaceDatasource,
    this.boardDatasource,
    this.sessionDatasource,
  );

  @override
  Future<Result<List<WorkspaceEntity>>> getWorkspaces() async {
    try {
      return Result.success(await boardDatasource.getWorkspaces());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceBoardEntity>> getBoard(String workspaceId) async {
    try {
      final board = await boardDatasource.getBoard(workspaceId);

      return board == null
          ? Result.failure(
              WorkspaceNotFoundFailure(workspaceId, StackTrace.current),
            )
          : Result.success(board);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<StoryDetailEntity>> getStory(StoryParamsEntity params) async {
    try {
      final storyWithWorkspace = await boardDatasource.getStory(
        params.workspaceId,
        params.storyId,
      );

      if (storyWithWorkspace == null) {
        return Result.failure(
          StoryNotFoundFailure(params.storyId, StackTrace.current),
        );
      }

      final (workspace, story) = storyWithWorkspace;
      final briefs = _briefsOf(workspace, story);

      return Result.success(
        StoryDetailEntity(
          workspace: workspace,
          story: story,
          nextAgent: switch (story.stage) {
            StoryStageEnum.backlog => briefs.productOwner(),
            StoryStageEnum.storyReview => briefs.techLead(),
            _ => null,
          },
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceStoryEntity>> addStory(
    AddStoryParamsEntity params,
  ) async {
    try {
      final workspace = await workspaceDatasource.getWorkspace(
        params.workspaceId,
      );

      if (workspace == null) {
        return Result.failure(
          WorkspaceNotFoundFailure(params.workspaceId, StackTrace.current),
        );
      }

      final id = await workspaceDatasource.createStory(
        workspace,
        title: params.title,
        request: params.request,
      );
      final story = await workspaceDatasource.getStory(workspace, id);

      return story == null
          ? Result.failure(StoryNotFoundFailure(id, StackTrace.current))
          : Result.success(story);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceAgentEntity>> startRefinement(
    StoryParamsEntity params,
  ) => _handOn(
    params,
    fromStages: {StoryStageEnum.backlog},
    toStage: StoryStageEnum.refining,
    agent: (briefs, story, sessionId) =>
        briefs.productOwner(sessionId: sessionId),
    sessionField: 'productOwnerSessionId',
  );

  @override
  Future<Result<WorkspaceAgentEntity>> requestStoryChanges(
    StoryParamsEntity params,
  ) => _handOn(
    params,
    fromStages: {StoryStageEnum.storyReview},
    toStage: StoryStageEnum.refining,
    agent: (briefs, story, sessionId) => _restored(
      story.productOwnerSessionId,
      sessionId,
      restore: (resumeId) => briefs.productOwner(
        resumeSessionId: resumeId,
        message: params.message,
      ),
      start: (id) => briefs.productOwner(sessionId: id),
    ),
    sessionField: 'productOwnerSessionId',
    keepsSession: (story) => story.productOwnerSessionId,
  );

  @override
  Future<Result<WorkspaceAgentEntity>> approveStory(StoryParamsEntity params) =>
      _handOn(
        params,
        fromStages: {StoryStageEnum.storyReview},
        toStage: StoryStageEnum.planning,
        agent: (briefs, story, sessionId) =>
            briefs.techLead(sessionId: sessionId),
        sessionField: 'techLeadSessionId',
      );

  @override
  Future<Result<WorkspaceAgentEntity>> requestPlanChanges(
    StoryParamsEntity params,
  ) => _handOn(
    params,
    fromStages: {StoryStageEnum.planReview},
    toStage: StoryStageEnum.planning,
    agent: (briefs, story, sessionId) => _restored(
      story.techLeadSessionId,
      sessionId,
      restore: (resumeId) =>
          briefs.techLead(resumeSessionId: resumeId, message: params.message),
      start: (id) => briefs.techLead(sessionId: id),
    ),
    sessionField: 'techLeadSessionId',
    keepsSession: (story) => story.techLeadSessionId,
  );

  @override
  Future<Result<WorkspaceAgentEntity>> resumeStoryAgent(
    StoryParamsEntity params,
  ) async {
    try {
      final (workspace, story) = await _find(
        params.workspaceId,
        params.storyId,
      );
      final briefs = _briefsOf(workspace, story);

      return switch (story.stage) {
        StoryStageEnum.refining => Result.success(
          _restored(
            story.productOwnerSessionId,
            sessionDatasource.newSessionId(),
            restore: (id) => briefs.productOwner(resumeSessionId: id),
            start: (id) => briefs.productOwner(sessionId: id),
          ),
        ),
        StoryStageEnum.planning => Result.success(
          _restored(
            story.techLeadSessionId,
            sessionDatasource.newSessionId(),
            restore: (id) => briefs.techLead(resumeSessionId: id),
            start: (id) => briefs.techLead(sessionId: id),
          ),
        ),
        _ => Result.failure(StoryStepFailure(story.id, StackTrace.current)),
      };
    } on Failure catch (failure) {
      return Result.failure(failure);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> approvePlan(StoryParamsEntity params) async {
    try {
      final (_, story) = await _find(params.workspaceId, params.storyId);

      if (story.stage != StoryStageEnum.planReview || story.tasks.isEmpty) {
        return Result.failure(StoryStepFailure(story.id, StackTrace.current));
      }

      await workspaceDatasource.updateStory(story, {
        'stage': _stage(StoryStageEnum.building),
        'feedback': '',
      });

      return const Result.success();
    } on Failure catch (failure) {
      return Result.failure(failure);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceAgentEntity>> answerTask(
    TaskParamsEntity params,
  ) async {
    try {
      final (workspace, story) = await _find(
        params.workspaceId,
        params.storyId,
      );
      final task = story.tasks
          .where((task) => task.id == params.taskId)
          .firstOrNull;

      if (task == null ||
          story.stage != StoryStageEnum.building ||
          task.status == WorkspaceTaskStatusEnum.todo) {
        return Result.failure(
          StoryStepFailure(params.taskId, StackTrace.current),
        );
      }

      final newSessionId = sessionDatasource.newSessionId();
      final agent = _restored(
        task.sessionId,
        newSessionId,
        restore: (id) => _briefsOf(
          workspace,
          story,
        ).developer(task, resumeSessionId: id, message: params.message),
        start: (id) =>
            _briefsOf(workspace, story).developer(task, sessionId: id),
      );

      await workspaceDatasource.updateTask(task, {
        'status': _taskStatus(WorkspaceTaskStatusEnum.running),
        'needs': '',
        'sessionId': agent.resumeSessionId ?? newSessionId,
      });

      return Result.success(agent);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> completeStory(StoryParamsEntity params) async {
    try {
      final (_, story) = await _find(params.workspaceId, params.storyId);

      if (story.isBuilt == false) {
        return Result.failure(StoryStepFailure(story.id, StackTrace.current));
      }

      for (final task in story.tasks) {
        await workspaceDatasource.updateTask(task, {
          'status': _taskStatus(WorkspaceTaskStatusEnum.done),
        });
      }

      await workspaceDatasource.updateStory(story, {
        'stage': _stage(StoryStageEnum.done),
      });

      return const Result.success();
    } on Failure catch (failure) {
      return Result.failure(failure);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<WorkspaceAgentEntity>>> startReadyTasks() async {
    try {
      final agents = <WorkspaceAgentEntity>[];

      for (final workspace in await workspaceDatasource.getWorkspaces()) {
        final stories = await workspaceDatasource.getStories(workspace);
        var running = stories
            .expand((story) => story.tasks)
            .where((task) => task.status == WorkspaceTaskStatusEnum.running)
            .length;

        for (final story in stories) {
          if (story.stage != StoryStageEnum.building) {
            continue;
          }

          for (final task in story.tasks) {
            if (running >= maxRunningTasks) {
              break;
            }

            if (task.status != WorkspaceTaskStatusEnum.todo ||
                task.waitingOn(story.tasks).isNotEmpty ||
                workspace.projectNamed(task.project) == null) {
              continue;
            }

            final sessionId = sessionDatasource.newSessionId();

            await workspaceDatasource.updateTask(task, {
              'status': _taskStatus(WorkspaceTaskStatusEnum.running),
              'sessionId': sessionId,
            });
            agents.add(
              _briefsOf(workspace, story).developer(task, sessionId: sessionId),
            );
            running++;
          }
        }
      }

      return Result.success(agents);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<WorkspaceAgentEntity>> _handOn(
    StoryParamsEntity params, {
    required Set<StoryStageEnum> fromStages,
    required StoryStageEnum toStage,
    required WorkspaceAgentEntity Function(
      WorkspaceBriefFormat briefs,
      WorkspaceStoryEntity story,
      String sessionId,
    )
    agent,
    required String sessionField,
    String? Function(WorkspaceStoryEntity story)? keepsSession,
  }) async {
    try {
      final (workspace, story) = await _find(
        params.workspaceId,
        params.storyId,
      );

      if (fromStages.contains(story.stage) == false) {
        return Result.failure(StoryStepFailure(story.id, StackTrace.current));
      }

      final sessionId = sessionDatasource.newSessionId();
      final startedAgent = agent(_briefsOf(workspace, story), story, sessionId);

      await workspaceDatasource.updateStory(story, {
        'stage': _stage(toStage),
        'feedback': params.message.trim(),
        sessionField: keepsSession?.call(story) ?? sessionId,
      });

      return Result.success(startedAgent);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// The agent's own session when it has one, so it keeps what it learnt;
  /// a new one otherwise.
  static WorkspaceAgentEntity _restored(
    String? previousSessionId,
    String newSessionId, {
    required WorkspaceAgentEntity Function(String sessionId) restore,
    required WorkspaceAgentEntity Function(String sessionId) start,
  }) => previousSessionId == null
      ? start(newSessionId)
      : restore(previousSessionId);

  Future<(WorkspaceEntity, WorkspaceStoryEntity)> _find(
    String workspaceId,
    String storyId,
  ) async {
    final workspace = await workspaceDatasource.getWorkspace(workspaceId);

    if (workspace == null) {
      throw WorkspaceNotFoundFailure(workspaceId, StackTrace.current);
    }

    final story = await workspaceDatasource.getStory(workspace, storyId);

    if (story == null) {
      throw StoryNotFoundFailure(storyId, StackTrace.current);
    }

    return (workspace, story);
  }

  WorkspaceBriefFormat _briefsOf(
    WorkspaceEntity workspace,
    WorkspaceStoryEntity story,
  ) => WorkspaceBriefFormat(
    workspace: workspace,
    story: story,
    procedurePath: workspaceDatasource.procedurePath,
  );

  static String _stage(StoryStageEnum stage) =>
      WorkspaceStoryModel.stageNames[stage]!;

  static String _taskStatus(WorkspaceTaskStatusEnum status) =>
      WorkspaceTaskModel.statusNames[status]!;
}
