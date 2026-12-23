import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/harness_tree_entity.dart';

abstract interface class HarnessLayerRepository {
  Future<Result<HarnessTreeEntity>> getTree();
}
