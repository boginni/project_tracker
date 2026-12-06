import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/harness_history_entity.dart';
import '../dto/entities/harness_version_detail_entity.dart';
import '../dto/entities/harness_version_entity.dart';

abstract interface class HarnessHistoryRepository {
  Future<Result<HarnessHistoryEntity>> getHistory();

  Future<Result<HarnessVersionDetailEntity>> getVersion(String hash);

  Future<Result<HarnessVersionEntity?>> commit(String message);
}
