import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sync_candidate_entity.dart';
import '../dto/entities/sync_detail_entity.dart';
import '../dto/params/request_sync_refactors_params_entity.dart';
import '../dto/params/start_sync_params_entity.dart';
import '../dto/params/sync_project_params_entity.dart';

abstract interface class SyncRepository {
  Future<Result<List<SyncDetailEntity>>> getSyncs();

  Future<Result<SyncDetailEntity>> getSyncDetail(String id);

  Future<Result<List<SyncCandidateEntity>>> getCandidates();

  Future<Result<SyncDetailEntity>> planSync(StartSyncParamsEntity params);

  Future<Result<SyncDetailEntity>> startSync(StartSyncParamsEntity params);

  Future<Result<SyncDetailEntity>> applyClaudeMdSuggestion(
    SyncProjectParamsEntity params,
  );

  Future<Result<SyncDetailEntity>> discardClaudeMdSuggestion(
    SyncProjectParamsEntity params,
  );

  Future<Result<SyncDetailEntity>> requestRefactors(
    RequestSyncRefactorsParamsEntity params,
  );
}
