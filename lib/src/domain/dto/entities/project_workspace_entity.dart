import '../enums/task_status_enum.dart';
import 'harness_file_diff_entity.dart';
import 'project_session_entity.dart';
import 'project_task_entity.dart';
import 'reminder_entity.dart';
import 'tracked_project_entity.dart';
import 'working_tree_entity.dart';

class ProjectWorkspaceEntity {
  final TrackedProjectEntity project;
  final String goals;
  final String goalsFilePath;
  final List<ReminderEntity> reminders;
  final List<ProjectTaskEntity> tasks;
  final WorkingTreeEntity? workingTree;
  final List<ProjectSessionEntity> sessions;
  final List<HarnessFileDiffEntity> diffs;

  const ProjectWorkspaceEntity({
    required this.project,
    this.goals = '',
    this.goalsFilePath = '',
    this.reminders = const [],
    this.tasks = const [],
    this.workingTree,
    this.sessions = const [],
    this.diffs = const [],
  });

  List<ProjectTaskEntity> tasksWith(TaskStatusEnum status) =>
      tasks.where((task) => task.status == status).toList();

  Set<String> get liveSessionIds => {
    for (final session in sessions)
      if (session.isLive) session.sessionId,
  };
}
