import '../enums/agent_session_status_enum.dart';
import '../enums/story_stage_enum.dart';
import '../enums/workspace_column_enum.dart';
import '../enums/workspace_task_status_enum.dart';
import 'workspace_task_entity.dart';

class WorkspaceStoryEntity {
  final String id;
  final String title;
  final String request;
  final StoryStageEnum stage;
  final String feedback;
  final String? productOwnerSessionId;
  final String? techLeadSessionId;
  final String storyMarkdown;
  final String planMarkdown;
  final List<WorkspaceTaskEntity> tasks;
  final String directory;
  final AgentSessionStatusEnum productOwnerStatus;
  final AgentSessionStatusEnum techLeadStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const WorkspaceStoryEntity({
    required this.id,
    required this.title,
    required this.directory,
    this.request = '',
    this.stage = StoryStageEnum.backlog,
    this.feedback = '',
    this.productOwnerSessionId,
    this.techLeadSessionId,
    this.storyMarkdown = '',
    this.planMarkdown = '',
    this.tasks = const [],
    this.productOwnerStatus = AgentSessionStatusEnum.untracked,
    this.techLeadStatus = AgentSessionStatusEnum.untracked,
    this.createdAt,
    this.updatedAt,
  });

  String get storyPath => '$directory/story.md';

  String get planPath => '$directory/plan.md';

  String get jsonPath => '$directory/story.json';

  String get tasksDirectory => '$directory/tasks';

  bool get isBuilt =>
      tasks.isNotEmpty && tasks.every((task) => task.status.isFinished);

  WorkspaceColumnEnum get column => switch (stage) {
    StoryStageEnum.backlog => WorkspaceColumnEnum.backlog,
    StoryStageEnum.refining ||
    StoryStageEnum.storyReview => WorkspaceColumnEnum.story,
    StoryStageEnum.planning ||
    StoryStageEnum.planReview => WorkspaceColumnEnum.plan,
    StoryStageEnum.building when isBuilt => WorkspaceColumnEnum.toTest,
    StoryStageEnum.building => WorkspaceColumnEnum.building,
    StoryStageEnum.done => WorkspaceColumnEnum.done,
  };

  /// The user has something to do: approve, answer an agent, or test.
  bool get needsUser =>
      stage == StoryStageEnum.storyReview ||
      stage == StoryStageEnum.planReview ||
      column == WorkspaceColumnEnum.toTest ||
      tasks.any(
        (task) =>
            task.status == WorkspaceTaskStatusEnum.blocked ||
            task.status == WorkspaceTaskStatusEnum.failed,
      );

  /// The agent of a stage where an agent works stopped without handing the
  /// story on.
  bool get isAgentStopped => switch (stage) {
    StoryStageEnum.refining => productOwnerStatus.isStopped,
    StoryStageEnum.planning => techLeadStatus.isStopped,
    _ => false,
  };
}
