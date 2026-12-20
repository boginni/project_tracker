import '../../../domain/dto/entities/workspace_story_entity.dart';
import '../../../domain/dto/entities/workspace_task_entity.dart';
import '../../../domain/dto/enums/story_stage_enum.dart';

class WorkspaceStoryModel {
  const WorkspaceStoryModel();

  static const stageNames = {
    StoryStageEnum.backlog: 'backlog',
    StoryStageEnum.refining: 'refining',
    StoryStageEnum.storyReview: 'story_review',
    StoryStageEnum.planning: 'planning',
    StoryStageEnum.planReview: 'plan_review',
    StoryStageEnum.building: 'building',
    StoryStageEnum.done: 'done',
  };

  WorkspaceStoryEntity fromJson(
    Map<String, dynamic> json, {
    required String id,
    required String directory,
    required String storyMarkdown,
    required String planMarkdown,
    required List<WorkspaceTaskEntity> tasks,
  }) {
    return WorkspaceStoryEntity(
      id: id,
      title: json['title'] as String? ?? id,
      request: json['request'] as String? ?? '',
      stage:
          stageNames.entries
              .where((entry) => entry.value == json['stage'])
              .firstOrNull
              ?.key ??
          StoryStageEnum.backlog,
      feedback: json['feedback'] as String? ?? '',
      productOwnerSessionId: _nonEmpty(json['productOwnerSessionId']),
      techLeadSessionId: _nonEmpty(json['techLeadSessionId']),
      storyMarkdown: storyMarkdown,
      planMarkdown: planMarkdown,
      tasks: tasks,
      directory: directory,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static String? _nonEmpty(Object? field) =>
      field is String && field.isNotEmpty ? field : null;
}
