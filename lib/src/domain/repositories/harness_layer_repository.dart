import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/harness_setup_entity.dart';
import '../dto/entities/harness_tree_entity.dart';
import '../dto/entities/project_group_entity.dart';
import '../dto/params/create_group_params_entity.dart';
import '../dto/params/create_setup_params_entity.dart';

abstract interface class HarnessLayerRepository {
  Future<Result<HarnessTreeEntity>> getTree();

  Future<Result<HarnessSetupEntity>> createSetup(
    CreateSetupParamsEntity params,
  );

  Future<Result<ProjectGroupEntity>> createGroup(
    CreateGroupParamsEntity params,
  );
}
