import '../../domain/dto/entities/workspace_board_entity.dart';
import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/entities/workspace_story_entity.dart';
import '../../domain/dto/entities/workspace_task_entity.dart';
import 'agent_session_datasource.dart';
import 'isolate_datasource.dart';
import 'workspace_datasource.dart';

/// Workspaces and stories as the pages show them, with how their agents are
/// doing, read off the UI thread.
class WorkspaceBoardDatasource {
  const WorkspaceBoardDatasource(
    this.workspaceDatasource,
    this.sessionDatasource,
    this.isolateDatasource,
  );

  final WorkspaceDatasource workspaceDatasource;
  final AgentSessionDatasource sessionDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<WorkspaceEntity>> getWorkspaces() =>
      isolateDatasource.run(workspaceDatasource.getWorkspaces);

  Future<WorkspaceBoardEntity?> getBoard(String id) =>
      isolateDatasource.run(() => _readBoard(id));

  Future<(WorkspaceEntity, WorkspaceStoryEntity)?> getStory(
    String workspaceId,
    String storyId,
  ) => isolateDatasource.run(() => _readStory(workspaceId, storyId));

  Future<WorkspaceBoardEntity?> _readBoard(String id) async {
    final workspace = await workspaceDatasource.getWorkspace(id);

    if (workspace == null) {
      return null;
    }

    return WorkspaceBoardEntity(
      workspace: workspace,
      stories: [
        for (final story in await workspaceDatasource.getStories(workspace))
          await _withStatuses(story),
      ],
    );
  }

  Future<(WorkspaceEntity, WorkspaceStoryEntity)?> _readStory(
    String workspaceId,
    String storyId,
  ) async {
    final workspace = await workspaceDatasource.getWorkspace(workspaceId);
    final story = workspace == null
        ? null
        : await workspaceDatasource.getStory(workspace, storyId);

    return workspace == null || story == null
        ? null
        : (workspace, await _withStatuses(story));
  }

  Future<WorkspaceStoryEntity> _withStatuses(WorkspaceStoryEntity story) async {
    return WorkspaceStoryEntity(
      id: story.id,
      title: story.title,
      directory: story.directory,
      request: story.request,
      stage: story.stage,
      feedback: story.feedback,
      productOwnerSessionId: story.productOwnerSessionId,
      techLeadSessionId: story.techLeadSessionId,
      storyMarkdown: story.storyMarkdown,
      planMarkdown: story.planMarkdown,
      productOwnerStatus: await sessionDatasource.status(
        story.productOwnerSessionId,
        startedAt: story.updatedAt,
      ),
      techLeadStatus: await sessionDatasource.status(
        story.techLeadSessionId,
        startedAt: story.updatedAt,
      ),
      tasks: [
        for (final task in story.tasks)
          WorkspaceTaskEntity(
            id: task.id,
            project: task.project,
            title: task.title,
            filePath: task.filePath,
            instructions: task.instructions,
            dependsOn: task.dependsOn,
            status: task.status,
            sessionId: task.sessionId,
            summary: task.summary,
            howToTest: task.howToTest,
            needs: task.needs,
            updatedAt: task.updatedAt,
            sessionStatus: await sessionDatasource.status(
              task.sessionId,
              startedAt: task.updatedAt,
            ),
          ),
      ],
      createdAt: story.createdAt,
      updatedAt: story.updatedAt,
    );
  }
}
