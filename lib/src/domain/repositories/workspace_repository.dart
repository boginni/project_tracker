import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/story_detail_entity.dart';
import '../dto/entities/workspace_agent_entity.dart';
import '../dto/entities/workspace_board_entity.dart';
import '../dto/entities/workspace_entity.dart';
import '../dto/entities/workspace_story_entity.dart';
import '../dto/params/add_story_params_entity.dart';
import '../dto/params/story_params_entity.dart';
import '../dto/params/task_params_entity.dart';

/// Each step that hands work to an agent records it first and returns the
/// agent to start, so the caller only launches it.
abstract interface class WorkspaceRepository {
  Future<Result<List<WorkspaceEntity>>> getWorkspaces();

  Future<Result<WorkspaceBoardEntity>> getBoard(String workspaceId);

  Future<Result<StoryDetailEntity>> getStory(StoryParamsEntity params);

  Future<Result<WorkspaceStoryEntity>> addStory(AddStoryParamsEntity params);

  /// Backlog → refining: the product owner writes the story.
  Future<Result<WorkspaceAgentEntity>> startRefinement(
    StoryParamsEntity params,
  );

  /// Story review → refining again, with the user's [StoryParamsEntity.message].
  Future<Result<WorkspaceAgentEntity>> requestStoryChanges(
    StoryParamsEntity params,
  );

  /// Story review → planning: the tech lead splits it into tasks.
  Future<Result<WorkspaceAgentEntity>> approveStory(StoryParamsEntity params);

  Future<Result<WorkspaceAgentEntity>> requestPlanChanges(
    StoryParamsEntity params,
  );

  /// Plan review → building; the dispatcher starts the tasks.
  Future<Result<void>> approvePlan(StoryParamsEntity params);

  /// The agent of a refining or planning story stopped: restore it to finish.
  Future<Result<WorkspaceAgentEntity>> resumeStoryAgent(
    StoryParamsEntity params,
  );

  /// A blocked or failed task's developer, restored with the user's answer.
  Future<Result<WorkspaceAgentEntity>> answerTask(TaskParamsEntity params);

  Future<Result<void>> completeStory(StoryParamsEntity params);

  /// Marks every task that can start now as running, within each workspace's
  /// limit, and returns their developers.
  Future<Result<List<WorkspaceAgentEntity>>> startReadyTasks();
}
