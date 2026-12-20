import '../enums/agent_session_status_enum.dart';
import '../enums/workspace_task_status_enum.dart';

class WorkspaceTaskEntity {
  final String id;
  final String project;
  final String title;
  final String instructions;
  final List<String> dependsOn;
  final WorkspaceTaskStatusEnum status;
  final String? sessionId;
  final String summary;
  final String howToTest;
  final String needs;
  final String filePath;
  final AgentSessionStatusEnum sessionStatus;
  final DateTime? updatedAt;

  const WorkspaceTaskEntity({
    required this.id,
    required this.project,
    required this.title,
    required this.filePath,
    this.instructions = '',
    this.dependsOn = const [],
    this.status = WorkspaceTaskStatusEnum.todo,
    this.sessionId,
    this.summary = '',
    this.howToTest = '',
    this.needs = '',
    this.sessionStatus = AgentSessionStatusEnum.untracked,
    this.updatedAt,
  });

  /// Its dependencies that aren't finished yet; a dependency on a task the plan
  /// doesn't have never finishes.
  List<String> waitingOn(List<WorkspaceTaskEntity> tasks) => [
    for (final id in dependsOn)
      if (!(tasks
              .where((task) => task.id == id)
              .firstOrNull
              ?.status
              .isFinished ??
          false))
        id,
  ];
}
