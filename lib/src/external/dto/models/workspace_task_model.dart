import '../../../domain/dto/entities/workspace_task_entity.dart';
import '../../../domain/dto/enums/workspace_task_status_enum.dart';

class WorkspaceTaskModel {
  const WorkspaceTaskModel();

  static const statusNames = {
    WorkspaceTaskStatusEnum.todo: 'todo',
    WorkspaceTaskStatusEnum.running: 'running',
    WorkspaceTaskStatusEnum.blocked: 'blocked',
    WorkspaceTaskStatusEnum.toTest: 'to_test',
    WorkspaceTaskStatusEnum.done: 'done',
    WorkspaceTaskStatusEnum.failed: 'failed',
  };

  /// Unknown statuses read as `failed`, so a half-written task shows up.
  WorkspaceTaskEntity fromJson(
    Map<String, dynamic> json, {
    required String id,
    required String filePath,
  }) {
    final status = json['status'];
    final dependsOn = json['dependsOn'];
    final sessionId = json['sessionId'];

    return WorkspaceTaskEntity(
      id: id,
      project: json['project'] as String? ?? '',
      title: json['title'] as String? ?? id,
      instructions: json['instructions'] as String? ?? '',
      dependsOn: [
        if (dependsOn is List) ...dependsOn.whereType<String>(),
      ],
      status: status == null
          ? WorkspaceTaskStatusEnum.todo
          : statusNames.entries
                    .where((entry) => entry.value == status)
                    .firstOrNull
                    ?.key ??
                WorkspaceTaskStatusEnum.failed,
      sessionId: sessionId is String && sessionId.isNotEmpty ? sessionId : null,
      summary: json['summary'] as String? ?? '',
      howToTest: json['howToTest'] as String? ?? '',
      needs: json['needs'] as String? ?? '',
      filePath: filePath,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }
}
