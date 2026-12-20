import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/alignment_detail_entity.dart';
import '../../domain/dto/entities/alignment_plan_entity.dart';
import '../../domain/dto/entities/alignment_run_entity.dart';
import '../../domain/dto/enums/principle_status_enum.dart';
import '../../domain/dto/params/start_alignment_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/alignment_repository.dart';
import '../datasources/agent_session_datasource.dart';
import '../datasources/alignment_datasource.dart';
import '../datasources/alignment_detail_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../formats/tracker_id_format.dart';

class AlignmentRepositoryImpl implements AlignmentRepository {
  final TrackerDatasource trackerDatasource;
  final AlignmentDatasource alignmentDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final AgentSessionDatasource sessionDatasource;
  final AlignmentDetailDatasource alignmentDetailDatasource;

  const AlignmentRepositoryImpl(
    this.trackerDatasource,
    this.alignmentDatasource,
    this.historyDatasource,
    this.sessionDatasource,
    this.alignmentDetailDatasource,
  );

  @override
  Future<Result<List<AlignmentDetailEntity>>> getAlignments() async {
    try {
      return Result.success(
        await alignmentDetailDatasource.getDetails(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AlignmentDetailEntity>> getAlignment(String id) async {
    try {
      final detail = await alignmentDetailDatasource.getDetail(id);

      if (detail == null) {
        return Result.failure(AlignmentNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AlignmentPlanEntity>> planAlignment(
    StartAlignmentParamsEntity params,
  ) async {
    try {
      final setups = await trackerDatasource.getSetups()
        ..sort((setup, otherSetup) => setup.compareByAge(otherSetup));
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
        id: const TrackerIdFormat().next(
          [
            for (final alignment in await alignmentDatasource.getAlignments())
              alignment.id,
          ],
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
          detail: await alignmentDetailDatasource.compose(run),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AlignmentDetailEntity>> startAlignment(
    StartAlignmentParamsEntity params,
  ) async {
    try {
      final planResult = await planAlignment(params);

      if (planResult.isFailure) {
        return Result.failure(planResult.failure);
      }

      final planned = planResult.success.detail.run;
      final run = AlignmentRunEntity(
        id: planned.id,
        setupId: planned.setupId,
        claudeMdPath: planned.claudeMdPath,
        principleIds: planned.principleIds,
        createdAt: planned.createdAt,
        version: planned.version,
        sessionId: sessionDatasource.newSessionId(),
      );

      await alignmentDatasource.createAlignment(run);

      return Result.success(
        await alignmentDetailDatasource.compose(run, shouldCheckSession: true),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
