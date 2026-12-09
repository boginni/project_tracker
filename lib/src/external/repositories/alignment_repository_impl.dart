import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/alignment_detail_entity.dart';
import '../../domain/dto/entities/alignment_entry_entity.dart';
import '../../domain/dto/entities/alignment_plan_entity.dart';
import '../../domain/dto/entities/alignment_run_entity.dart';
import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/enums/principle_status_enum.dart';
import '../../domain/dto/params/start_alignment_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/alignment_repository.dart';
import '../datasources/alignment_datasource.dart';
import '../datasources/background_runner.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'alignment_agent_planner.dart';

class AlignmentRepositoryImpl implements AlignmentRepository {
  final TrackerDatasource trackerDatasource;
  final AlignmentDatasource alignmentDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final BackgroundRunner backgroundRunner;

  const AlignmentRepositoryImpl(
    this.trackerDatasource,
    this.alignmentDatasource,
    this.historyDatasource,
    this.backgroundRunner,
  );

  @override
  Future<Result<List<AlignmentDetailEntity>>> getAlignments() async {
    try {
      return Result.success(
        await _alignmentsInBackground(
          backgroundRunner,
          trackerDatasource,
          alignmentDatasource,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<List<AlignmentDetailEntity>> _alignmentsInBackground(
    BackgroundRunner runner,
    TrackerDatasource tracker,
    AlignmentDatasource alignments,
  ) => runner.run(() async {
    final runs = await alignments.getAlignments();

    return [for (final run in runs) await _compose(tracker, alignments, run)];
  });

  @override
  Future<Result<AlignmentDetailEntity>> getAlignment(String id) async {
    try {
      final detail = await _alignmentInBackground(
        backgroundRunner,
        trackerDatasource,
        alignmentDatasource,
        id,
      );

      if (detail == null) {
        return Result.failure(AlignmentNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<AlignmentDetailEntity?> _alignmentInBackground(
    BackgroundRunner runner,
    TrackerDatasource tracker,
    AlignmentDatasource alignments,
    String id,
  ) => runner.run(() async {
    final run = await alignments.getAlignment(id);

    return run == null ? null : _compose(tracker, alignments, run);
  });

  @override
  Future<Result<AlignmentPlanEntity>> planAlignment(
    StartAlignmentParamsEntity params,
  ) async {
    try {
      return await _plan(params);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AlignmentDetailEntity>> startAlignment(
    StartAlignmentParamsEntity params,
  ) async {
    try {
      final plan = await _plan(params);

      if (plan.isFailure) {
        return Result.failure(plan.failure);
      }

      final run = plan.success.detail.run;
      await alignmentDatasource.createAlignment(run);

      return Result.success(
        await _compose(trackerDatasource, alignmentDatasource, run),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<AlignmentPlanEntity>> _plan(
    StartAlignmentParamsEntity params,
  ) async {
    final setups = await trackerDatasource.getSetups()
      ..sort(_oldestFirst);
    final setup =
        setups.where((setup) => setup.id == params.setupId).firstOrNull ??
        setups.firstOrNull;

    if (setup == null) {
      return Result.failure(NoSetupToAlignFailure(StackTrace.current));
    }

    final principles =
        (await trackerDatasource.getPrinciples())
            .where(
              (principle) => principle.status == PrincipleStatusEnum.active,
            )
            .toList()
          ..sort((a, b) => b.importance.compareTo(a.importance));

    if (principles.isEmpty) {
      return Result.failure(NoActivePrinciplesFailure(StackTrace.current));
    }

    final now = DateTime.now();
    final run = AlignmentRunEntity(
      id: await _nextId(
        '${setup.id}-${now.toIso8601String().substring(0, 10)}',
      ),
      setupId: setup.id,
      claudeMdPath: setup.claudeMdPath,
      principleIds: [for (final principle in principles) principle.id],
      createdAt: now,
      version: await historyDatasource.head(),
    );

    return Result.success(
      AlignmentPlanEntity(
        setups: setups,
        detail: await _compose(trackerDatasource, alignmentDatasource, run),
      ),
    );
  }

  static Future<AlignmentDetailEntity> _compose(
    TrackerDatasource tracker,
    AlignmentDatasource alignments,
    AlignmentRunEntity run,
  ) async {
    final principles = {
      for (final principle in await tracker.getPrinciples())
        principle.id: principle,
    };
    final results = await alignments.getResults(run.id);
    final entries = [
      for (final id in run.principleIds)
        AlignmentEntryEntity(
          principleId: id,
          title: principles[id]?.title ?? id,
          resultFilePath: alignments.resultFilePath(run.id, id),
          result: results[id],
        ),
    ];

    return AlignmentDetailEntity(
      run: run,
      entries: entries,
      procedurePath: alignments.procedurePath,
      procedure: await alignments.readProcedure() ?? '',
      agent: AlignmentAgentPlanner(
        run: run,
        entries: entries,
        repositoryDirectory: tracker.repositoryDirectory,
        principlesDirectory: tracker.principlesDirectory,
        procedurePath: alignments.procedurePath,
      ).plan(),
    );
  }

  Future<String> _nextId(String slug) async {
    final existing = await alignmentDatasource.getAlignments();
    final number = existing
        .map((run) => int.tryParse(run.id.split('-').first) ?? 0)
        .fold(0, (highest, value) => value > highest ? value : highest);

    return '${(number + 1).toString().padLeft(4, '0')}-$slug';
  }

  static int _oldestFirst(HarnessSetupEntity a, HarnessSetupEntity b) {
    final byDate = (a.createdAt ?? DateTime(9999)).compareTo(
      b.createdAt ?? DateTime(9999),
    );

    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }
}
