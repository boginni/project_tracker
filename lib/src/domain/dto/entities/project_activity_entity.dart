import 'package:feature_git/feature_git.dart';

import '../enums/task_status_enum.dart';
import 'project_session_entity.dart';
import 'project_task_entity.dart';
import 'reminder_entity.dart';
import 'tracked_project_entity.dart';

class ProjectActivityEntity {
  final TrackedProjectEntity project;
  final String goals;
  final String goalsFilePath;
  final List<ReminderEntity> reminders;
  final List<ProjectTaskEntity> tasks;
  final WorkingTreeEntity? workingTree;
  final List<ProjectSessionEntity> sessions;
  final List<FileDiffEntity> diffs;

  /// Not pushed yet; [localCommitCount] can be larger than the list.
  final List<CommitEntity> localCommits;
  final int localCommitCount;

  /// On the upstream, not pulled yet, as of the last fetch.
  final List<CommitEntity> remoteCommits;

  /// The files under the project's `secrets/`, by path, never read.
  final List<String> secretPaths;

  const ProjectActivityEntity({
    required this.project,
    this.goals = '',
    this.goalsFilePath = '',
    this.reminders = const [],
    this.tasks = const [],
    this.workingTree,
    this.sessions = const [],
    this.diffs = const [],
    this.localCommits = const [],
    this.localCommitCount = 0,
    this.remoteCommits = const [],
    this.secretPaths = const [],
  });

  int get uncommittedCount => workingTree?.files.length ?? 0;

  int get remoteCommitCount => workingTree?.behind ?? 0;

  List<ProjectTaskEntity> tasksWith(TaskStatusEnum status) =>
      tasks.where((task) => task.status == status).toList();

  Set<String> get liveSessionIds => {
    for (final session in sessions)
      if (session.isLive) session.sessionId,
  };
}
