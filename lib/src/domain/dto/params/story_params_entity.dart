class StoryParamsEntity {
  final String workspaceId;
  final String storyId;

  /// What the user wants changed or answers; empty to approve or go on.
  final String message;

  const StoryParamsEntity({
    required this.workspaceId,
    required this.storyId,
    this.message = '',
  });
}
