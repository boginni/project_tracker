import 'workspace_entity.dart';
import 'workspace_story_entity.dart';

class WorkspaceBoardEntity {
  final WorkspaceEntity workspace;
  final List<WorkspaceStoryEntity> stories;

  const WorkspaceBoardEntity({required this.workspace, required this.stories});
}
