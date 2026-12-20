class TaskParamsEntity {
  final String workspaceId;
  final String storyId;
  final String taskId;
  final String message;

  const TaskParamsEntity({
    required this.workspaceId,
    required this.storyId,
    required this.taskId,
    this.message = '',
  });
}
