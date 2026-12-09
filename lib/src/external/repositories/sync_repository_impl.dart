import 'package:error_handler_with_result/error_handler_with_result.dart';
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
import '../../domain/dto/enums/fix_status_enum.dart';
import '../../domain/dto/enums/sync_target_kind_enum.dart';
import '../../domain/dto/params/request_sync_refactors_params_entity.dart';
import '../../domain/dto/params/start_sync_params_entity.dart';
import '../../domain/dto/params/sync_project_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/background_runner.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/source_stats_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'sync_agent_planner.dart';

class SyncRepositoryImpl implements SyncRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final SourceStatsDatasource sourceStatsDatasource;
  final HarnessDatasource harnessDatasource;
  final BackgroundRunner backgroundRunner;

  const SyncRepositoryImpl(
    this.trackerDatasource,
    this.historyDatasource,
    this.sourceStatsDatasource,
    this.harnessDatasource,
    this.backgroundRunner,
  );

  @override
  Future<Result<List<SyncDetailEntity>>> getSyncs() async {
    try {
      final syncs = await trackerDatasource.getSyncs();

      return Result.success([
        for (final sync in syncs.reversed) ?await _detail(sync.id),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SyncDetailEntity>> getSyncDetail(String id) async {
    try {
      final detail = await _detail(id);

      if (detail == null) {
        return Result.failure(SyncNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<SyncCandidateEntity>>> getCandidates() async {
    try {
      return Result.success(
        await _candidatesInBackground(
          backgroundRunner,
          trackerDatasource,
          sourceStatsDatasource,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<List<SyncCandidateEntity>> _candidatesInBackground(
    BackgroundRunner runner,
    TrackerDatasource tracker,
    SourceStatsDatasource sourceStats,
  ) => runner.run(() async {
    final projects = await tracker.getProjects();

    return [
      for (final project in projects)
        SyncCandidateEntity(
          project: project,
          groupId: project.groupId,
          sourceLines: await sourceStats.countSourceLines(project.path),
        ),
    ];
  });

  @override
  Future<Result<SyncDetailEntity>> planSync(
    StartSyncParamsEntity params,
  ) async {
    try {
      final failure = await _checkTargets(params);

      if (failure != null) {
        return Result.failure(failure);
      }

      final sync = await _newSync(params);

      return Result.success(
        await _compose(sync, {
          for (final project in await trackerDatasource.getProjects())
            project.name: project,
        }, const {}),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SyncDetailEntity>> startSync(
    StartSyncParamsEntity params,
  ) async {
    try {
      final failure = await _checkTargets(params);

      if (failure != null) {
        return Result.failure(failure);
      }

      final sync = await _newSync(params);
      final id = sync.id;

      await trackerDatasource.saveSync(
        SyncRunEntity(
          id: id,
          mode: sync.mode,
          targets: sync.targets,
          createdAt: sync.createdAt,
          version: await historyDatasource.head(),
        ),
      );

      for (final name in sync.projects) {
        await trackerDatasource.saveSyncReportRequest(
          syncId: id,
          project: name,
          mode: params.mode,
        );
      }

      return await _required(id);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Failure?> _checkTargets(StartSyncParamsEntity params) async {
    final names = [
      for (final target in params.targets) ...target.projects,
    ];

    if (names.isEmpty) {
      return EmptySyncFailure(StackTrace.current);
    }

    final tracked = {
      for (final project in await trackerDatasource.getProjects()) project.name,
    };

    for (final name in names) {
      if (!tracked.contains(name)) {
        return ProjectNotFoundFailure(name, StackTrace.current);
      }
    }

    return null;
  }

  Future<SyncRunEntity> _newSync(StartSyncParamsEntity params) async {
    final now = DateTime.now();

    return SyncRunEntity(
      id: await _nextId(
        '${params.mode.name}-${now.toIso8601String().substring(0, 10)}',
      ),
      mode: params.mode,
      targets: params.targets,
      createdAt: now,
    );
  }

  @override
  Future<Result<SyncDetailEntity>> requestRefactors(
    RequestSyncRefactorsParamsEntity params,
  ) async {
    try {
      if (await trackerDatasource.getSync(params.syncId) == null) {
        return Result.failure(
          SyncNotFoundFailure(params.syncId, StackTrace.current),
        );
      }

      for (final project in params.projects) {
        await trackerDatasource.updateSyncReport(params.syncId, project, {
          'refactorStatus': FixStatusEnum.requested.name,
          'refactorSummary': '',
        });
      }

      return await _required(params.syncId);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<SyncDetailEntity>> _required(String id) async {
    final detail = await _detail(id);

    if (detail == null) {
      return Result.failure(SyncNotFoundFailure(id, StackTrace.current));
    }

    return Result.success(detail);
  }

  Future<SyncDetailEntity?> _detail(String id) async {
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

    return _compose(sync, projects, reports);
  }

  Future<SyncDetailEntity> _compose(
    SyncRunEntity sync,
    Map<String, TrackedProjectEntity> projects,
    Map<String, SyncReportEntity> reports,
  ) async {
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
    final entries = [
      for (final name in sync.projects)
        if (projects[name] case final project?)
          await _entry(sync, project, reports[name], groups, setups),
    ];

    return SyncDetailEntity(
      sync: sync,
      procedurePath: procedurePath,
      procedure: await trackerDatasource.readTextFile(procedurePath) ?? '',
      groupDirectories: groupDirectories,
      projects: entries,
      agents: SyncAgentPlanner(
        sync: sync,
        projects: entries,
        procedurePath: procedurePath,
        groupDirectories: groupDirectories,
      ).plan(),
    );
  }

  Future<SyncProjectEntity> _entry(
    SyncRunEntity sync,
    TrackedProjectEntity project,
    SyncReportEntity? report,
    Map<String, ProjectGroupEntity> groups,
    Map<String, HarnessSetupEntity> setups,
  ) async {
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

  @override
  Future<Result<SyncDetailEntity>> applyClaudeMdSuggestion(
    SyncProjectParamsEntity params,
  ) async {
    try {
      final sync = await trackerDatasource.getSync(params.syncId);

      if (sync == null) {
        return Result.failure(
          SyncNotFoundFailure(params.syncId, StackTrace.current),
        );
      }

      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == params.project)
          .firstOrNull;

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(params.project, StackTrace.current),
        );
      }

      final suggested = await trackerDatasource.readTextFile(
        trackerDatasource.syncClaudeMdSuggestionPath(sync.id, project.name),
      );

      if (suggested == null) {
        return Result.failure(
          ClaudeMdSuggestionNotFoundFailure(project.name, StackTrace.current),
        );
      }

      await harnessDatasource.writeHarnessFile(
        project.path,
        'CLAUDE.md',
        suggested,
      );

      final version = sync.version ?? await historyDatasource.head();
      await trackerDatasource.saveProjects([
        for (final other in projects)
          other.name == project.name
              ? other.withHarnessVersion(version)
              : other,
      ]);
      await trackerDatasource.updateSyncReport(sync.id, project.name, {
        'claudeMdStatus': 'applied',
      });

      return await _required(sync.id);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SyncDetailEntity>> discardClaudeMdSuggestion(
    SyncProjectParamsEntity params,
  ) async {
    try {
      if (await trackerDatasource.getSync(params.syncId) == null) {
        return Result.failure(
          SyncNotFoundFailure(params.syncId, StackTrace.current),
        );
      }

      await trackerDatasource.updateSyncReport(params.syncId, params.project, {
        'claudeMdStatus': 'discarded',
      });

      return await _required(params.syncId);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<String> _nextId(String slug) async {
    final existing = await trackerDatasource.getSyncs();
    final number = existing
        .map((sync) => int.tryParse(sync.id.split('-').first) ?? 0)
        .fold(0, (highest, value) => value > highest ? value : highest);

    return '${(number + 1).toString().padLeft(4, '0')}-$slug';
  }
}
