import '../enums/task_status_enum.dart';

class ProjectTaskEntity {
  final String id;
  final String title;
  final String description;
  final TaskStatusEnum status;
  final String? sessionId;
  final String summary;
  final String howToTest;
  final String filePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProjectTaskEntity({
    required this.id,
    required this.title,
    required this.filePath,
    this.description = '',
    this.status = TaskStatusEnum.todo,
    this.sessionId,
    this.summary = '',
    this.howToTest = '',
    this.createdAt,
    this.updatedAt,
  });

  ProjectTaskEntity withStatus(
    TaskStatusEnum status, {
    required String? sessionId,
  }) => ProjectTaskEntity(
    id: id,
    title: title,
    filePath: filePath,
    description: description,
    status: status,
    sessionId: sessionId,
    summary: summary,
    howToTest: howToTest,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );
}
