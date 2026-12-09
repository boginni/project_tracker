import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/harness_principle_entity.dart';
import '../dto/entities/principle_catalog_entity.dart';
import '../dto/entities/principle_detail_entity.dart';
import '../dto/entities/principle_group_entity.dart';
import '../dto/entities/principle_writing_brief_entity.dart';
import '../dto/params/create_principle_params_entity.dart';
import '../dto/params/save_principle_group_params_entity.dart';
import '../dto/params/save_principle_params_entity.dart';

abstract interface class PrincipleRepository {
  Future<Result<PrincipleCatalogEntity>> getPrinciples();

  Future<Result<PrincipleDetailEntity>> getPrinciple(String id);

  Future<Result<HarnessPrincipleEntity>> createPrinciple(
    CreatePrincipleParamsEntity params,
  );

  Future<Result<PrincipleDetailEntity>> savePrinciple(
    SavePrincipleParamsEntity params,
  );

  Future<Result<void>> deletePrinciple(String id);

  Future<Result<PrincipleWritingBriefEntity>> planWritingImprovement(
    String id,
  );

  Future<Result<PrincipleDetailEntity>> applySuggestion(String id);

  Future<Result<PrincipleDetailEntity>> discardSuggestion(String id);

  Future<Result<PrincipleGroupEntity>> savePrincipleGroup(
    SavePrincipleGroupParamsEntity params,
  );

  Future<Result<void>> deletePrincipleGroup(String id);
}
