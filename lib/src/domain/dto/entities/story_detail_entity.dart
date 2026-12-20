import 'workspace_agent_entity.dart';
import 'workspace_entity.dart';
import 'workspace_story_entity.dart';

class StoryDetailEntity {
  final WorkspaceEntity workspace;
  final WorkspaceStoryEntity story;

  /// The agent the story's next step starts, as it will be briefed.
  final WorkspaceAgentEntity? nextAgent;

  const StoryDetailEntity({
    required this.workspace,
    required this.story,
    this.nextAgent,
  });
}
