import '../../../domain/dto/entities/project_task_entity.dart';
import '../../../domain/dto/enums/task_status_enum.dart';

class ProjectTaskModel extends ProjectTaskEntity {
  const ProjectTaskModel({
    required super.id,
    required super.title,
    required super.filePath,
    super.description,
    super.status,
    super.sessionId,
    super.summary,
    super.howToTest,
    super.createdAt,
    super.updatedAt,
  });

  factory ProjectTaskModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
    required String filePath,
  }) {
    final sessionId = json['sessionId'] as String? ?? '';

    return ProjectTaskModel(
      id: json['id'] as String? ?? fallbackId,
      title: json['title'] as String? ?? fallbackId,
      filePath: filePath,
      description: json['description'] as String? ?? '',
      status: statusFromJson(json['status']),
      sessionId: sessionId.isEmpty ? null : sessionId,
      summary: json['summary'] as String? ?? '',
      howToTest: json['howToTest'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static TaskStatusEnum statusFromJson(Object? status) {
    return switch (status) {
      'running' => TaskStatusEnum.running,
      'to_test' => TaskStatusEnum.toTest,
      'done' => TaskStatusEnum.done,
      _ => TaskStatusEnum.todo,
    };
  }

  static String statusToJson(TaskStatusEnum status) {
    return switch (status) {
      TaskStatusEnum.todo => 'todo',
      TaskStatusEnum.running => 'running',
      TaskStatusEnum.toTest => 'to_test',
      TaskStatusEnum.done => 'done',
    };
  }

  static Map<String, dynamic> toJson(ProjectTaskEntity task) {
    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'status': statusToJson(task.status),
      'sessionId': ?task.sessionId,
      'summary': task.summary,
      'howToTest': task.howToTest,
      'createdAt': ?task.createdAt?.toIso8601String(),
      'updatedAt': ?task.updatedAt?.toIso8601String(),
    };
  }
}
