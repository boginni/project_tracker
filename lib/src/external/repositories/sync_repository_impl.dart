import '../../domain/dto/entities/sync_target_entity.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sync_candidate_entity.dart';
import '../../domain/dto/entities/sync_detail_entity.dart';
import '../../domain/dto/entities/sync_run_entity.dart';
import '../../domain/dto/enums/fix_status_enum.dart';
import '../../domain/dto/params/request_sync_refactors_params_entity.dart';
import '../../domain/dto/params/start_sync_params_entity.dart';
import '../../domain/dto/params/sync_project_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/agent_session_datasource.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/sync_detail_datasource.dart';
import '../datasources/tracker_datasource.dart';

class SyncRepositoryImpl implements SyncRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final HarnessDatasource harnessDatasource;
  final AgentSessionDatasource sessionDatasource;
  final SyncDetailDatasource syncDetailDatasource;

  const SyncRepositoryImpl(
    this.trackerDatasource,
    this.historyDatasource,
    this.harnessDatasource,
    this.sessionDatasource,
    this.syncDetailDatasource,
  );

  @override
  Future<Result<List<SyncDetailEntity>>> getSyncs() async {
    try {
      final syncs = await trackerDatasource.getSyncs();

      return Result.success([
        for (final sync in syncs.reversed)
          ?await syncDetailDatasource.getDetail(sync.id),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SyncDetailEntity>> getSyncDetail(String id) async {
    try {
      final detail = await syncDetailDatasource.getDetail(id);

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
        await syncDetailDatasource.getCandidates(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SyncDetailEntity>> planSync(
    StartSyncParamsEntity params,
  ) async {
    try {
      final projects = await trackerDatasource.getProjects();
      final failure = params.failureFor(projects);

      if (failure != null) {
        return Result.failure(failure);
      }

      final sync = await syncDetailDatasource.planRun(params);

      return Result.success(
        await syncDetailDatasource.compose(sync, {
          for (final project in projects) project.name: project,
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
      final projects = await trackerDatasource.getProjects();
      final failure = params.failureFor(projects);

      if (failure != null) {
        return Result.failure(failure);
      }

      final sync = await syncDetailDatasource.planRun(params);
      final id = sync.id;

      await trackerDatasource.saveSync(
        SyncRunEntity(
          id: id,
          mode: sync.mode,
          targets: [
            for (final target in sync.targets)
              SyncTargetEntity(
                kind: target.kind,
                id: target.id,
                projects: target.projects,
                sessionId: sessionDatasource.newSessionId(),
              ),
          ],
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

      final detail = await syncDetailDatasource.getDetail(id);

      return detail == null
          ? Result.failure(
              SyncNotFoundFailure(id, StackTrace.current),
            )
          : Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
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

      final detail = await syncDetailDatasource.getDetail(params.syncId);

      return detail == null
          ? Result.failure(
              SyncNotFoundFailure(params.syncId, StackTrace.current),
            )
          : Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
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
        for (final trackedProject in projects)
          trackedProject.name == project.name
              ? trackedProject.withHarnessVersion(version)
              : trackedProject,
      ]);
      await trackerDatasource.updateSyncReport(sync.id, project.name, {
        'claudeMdStatus': 'applied',
      });

      final detail = await syncDetailDatasource.getDetail(sync.id);

      return detail == null
          ? Result.failure(
              SyncNotFoundFailure(sync.id, StackTrace.current),
            )
          : Result.success(detail);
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

      final detail = await syncDetailDatasource.getDetail(params.syncId);

      return detail == null
          ? Result.failure(
              SyncNotFoundFailure(params.syncId, StackTrace.current),
            )
          : Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
