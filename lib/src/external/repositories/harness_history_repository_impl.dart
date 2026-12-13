import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/harness_history_entity.dart';
import '../../domain/dto/entities/harness_version_detail_entity.dart';
import '../../domain/dto/entities/harness_version_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/harness_history_repository.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/harness_snapshot_datasource.dart';

class HarnessHistoryRepositoryImpl implements HarnessHistoryRepository {
  final HarnessHistoryDatasource historyDatasource;
  final HarnessSnapshotDatasource snapshotDatasource;

  const HarnessHistoryRepositoryImpl(
    this.historyDatasource,
    this.snapshotDatasource,
  );

  @override
  Future<Result<HarnessHistoryEntity>> getHistory() async {
    try {
      return Result.success(await snapshotDatasource.getHistory());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessVersionDetailEntity>> getVersion(String hash) async {
    try {
      final detail = await snapshotDatasource.getVersion(hash);

      if (detail == null) {
        return Result.failure(VersionNotFoundFailure(hash, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessVersionEntity?>> commit(String message) async {
    try {
      await snapshotDatasource.takeSnapshot();

      final hash = await historyDatasource.commit(message.trim());

      return Result.success(
        hash == null ? null : await historyDatasource.version(hash),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
