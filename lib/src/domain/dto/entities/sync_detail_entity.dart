import '../enums/sync_report_status_enum.dart';
import '../enums/sync_verdict_enum.dart';
import 'sync_agent_entity.dart';
import 'sync_project_entity.dart';
import 'sync_run_entity.dart';

class SyncDetailEntity {
  final SyncRunEntity sync;
  final List<SyncProjectEntity> projects;
  final String procedurePath;
  final String procedure;
  final Map<String, String> groupDirectories;
  final List<SyncAgentEntity> agents;

  const SyncDetailEntity({
    required this.sync,
    required this.projects,
    required this.procedurePath,
    this.procedure = '',
    this.groupDirectories = const {},
    this.agents = const [],
  });

  int countOf(SyncVerdictEnum verdict) => projects
      .where(
        (entry) =>
            entry.report?.status == SyncReportStatusEnum.done &&
            entry.report?.verdict == verdict,
      )
      .length;

  int get stoppedCount =>
      projects.where((entry) => entry.agentStatus?.isStopped ?? false).length;

  int get runningCount =>
      countWithStatus(SyncReportStatusEnum.requested) - stoppedCount;

  int countWithStatus(SyncReportStatusEnum status) => projects
      .where(
        (entry) =>
            (entry.report?.status ?? SyncReportStatusEnum.requested) == status,
      )
      .length;
}
