import '../../domain/dto/enums/sync_report_status_enum.dart';
import '../../domain/dto/enums/agent_session_status_enum.dart';
import 'package:path/path.dart' as p;
import '../../domain/dto/entities/claude_md_suggestion_entity.dart';
import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/sync_candidate_entity.dart';
import '../../domain/dto/entities/sync_detail_entity.dart';
import '../../domain/dto/entities/sync_project_entity.dart';
import '../../domain/dto/entities/sync_report_entity.dart';
import '../../domain/dto/entities/sync_run_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/enums/claude_md_suggestion_status_enum.dart';
import '../../domain/dto/enums/sync_target_kind_enum.dart';
import '../../domain/dto/params/start_sync_params_entity.dart';
import 'agent_session_datasource.dart';
import 'isolate_datasource.dart';
import 'source_stats_datasource.dart';
import 'tracker_datasource.dart';
import '../formats/sync_brief_format.dart';
import '../formats/tracker_id_format.dart';

/// A sync with what its agents wrote so far.
class SyncDetailDatasource {
  const SyncDetailDatasource(
    this.trackerDatasource,
    this.sourceStatsDatasource,
    this.sessionDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final SourceStatsDatasource sourceStatsDatasource;
  final AgentSessionDatasource sessionDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<SyncCandidateEntity>> getCandidates() =>
      isolateDatasource.run(_readCandidates);

  Future<List<SyncCandidateEntity>> _readCandidates() async {
    final projects = await trackerDatasource.getProjects();

    return [
      for (final project in projects)
        SyncCandidateEntity(
          project: project,
          groupId: project.groupId,
          sourceLines: await sourceStatsDatasource.countSourceLines(
            project.path,
          ),
        ),
    ];
  }

  Future<SyncRunEntity> planRun(StartSyncParamsEntity params) async {
    final now = DateTime.now();

    return SyncRunEntity(
      id: const TrackerIdFormat().next([
        for (final sync in await trackerDatasource.getSyncs()) sync.id,
      ], '${params.mode.name}-${now.toIso8601String().substring(0, 10)}'),
      mode: params.mode,
      targets: params.targets,
      createdAt: now,
    );
  }

  Future<SyncDetailEntity?> getDetail(String id) async {
    final sync = await trackerDatasource.getSync(id);

    if (sync == null) {
      return null;
    }

    final projects = {
      for (final project in await trackerDatasource.getProjects())
        project.name: project,
    };

    final reports = {
      for (final report in await trackerDatasource.getSyncReports(id))
        report.project: report,
    };

    return compose(sync, projects, reports, shouldCheckSessions: true);
  }

  Future<SyncDetailEntity> compose(
    SyncRunEntity sync,
    Map<String, TrackedProjectEntity> projects,
    Map<String, SyncReportEntity> reports, {
    bool shouldCheckSessions = false,
  }) async {
    final procedurePath = trackerDatasource.syncProcedurePath;
    final groupDirectories = {
      for (final target in sync.targets)
        if (target.kind == SyncTargetKindEnum.group)
          target.id: trackerDatasource.groupDirectory(target.id),
    };

    final groups = {
      for (final group in await trackerDatasource.getGroups()) group.id: group,
    };

    final setups = {
      for (final setup in await trackerDatasource.getSetups()) setup.id: setup,
    };

    final sessionStatuses = shouldCheckSessions
        ? await _sessionStatuses(sync, reports)
        : const <String, AgentSessionStatusEnum>{};
    final statusByProject = {
      for (final target in sync.targets)
        if (sessionStatuses[target.id] case final status?)
          for (final name in target.projects) name: status,
    };

    final entries = [
      for (final name in sync.projects)
        if (projects[name] case final project?)
          await _projectEntry(
            sync,
            project,
            reports[name],
            groups,
            setups,
            agentStatus: statusByProject[name],
          ),
    ];

    return SyncDetailEntity(
      sync: sync,
      procedurePath: procedurePath,
      procedure: await trackerDatasource.readTextFile(procedurePath) ?? '',
      groupDirectories: groupDirectories,
      projects: entries,
      agents: SyncBriefFormat(
        sync: sync,
        projects: entries,
        procedurePath: procedurePath,
        groupDirectories: groupDirectories,
        sessionStatuses: sessionStatuses,
      ).agents(),
    );
  }

  Future<SyncProjectEntity> _projectEntry(
    SyncRunEntity sync,
    TrackedProjectEntity project,
    SyncReportEntity? report,
    Map<String, ProjectGroupEntity> groups,
    Map<String, HarnessSetupEntity> setups, {
    AgentSessionStatusEnum? agentStatus,
  }) async {
    final group = groups[project.groupId];
    final setup = setups[group?.setupId ?? project.setupId];
    final suggestionPath = trackerDatasource.syncClaudeMdSuggestionPath(
      sync.id,
      project.name,
    );
    final suggested = await trackerDatasource.readTextFile(suggestionPath);

    return SyncProjectEntity(
      project: project,
      reportFilePath: trackerDatasource.syncReportFilePath(
        sync.id,
        project.name,
      ),
      report: report,
      agentStatus: report?.status == SyncReportStatusEnum.requested
          ? agentStatus
          : null,
      baseFiles: [?setup?.claudeMdPath, ?group?.claudeMdPath],
      claudeMdSuggestionPath: suggestionPath,
      claudeMdSuggestion: suggested == null
          ? null
          : ClaudeMdSuggestionEntity(
              current:
                  await trackerDatasource.readTextFile(
                    p.join(project.path, 'CLAUDE.md'),
                  ) ??
                  '',
              suggested: suggested,
              summary: report?.claudeMdSummary ?? '',
              status:
                  report?.claudeMdStatus ??
                  ClaudeMdSuggestionStatusEnum.pending,
            ),
    );
  }

  Future<Map<String, AgentSessionStatusEnum>> _sessionStatuses(
    SyncRunEntity sync,
    Map<String, SyncReportEntity> reports,
  ) async {
    return {
      for (final target in sync.targets)
        if (target.projects.any(
          (name) => reports[name]?.status == SyncReportStatusEnum.requested,
        ))
          target.id: await sessionDatasource.status(
            target.sessionId,
            startedAt: sync.createdAt,
          ),
    };
  }
}
