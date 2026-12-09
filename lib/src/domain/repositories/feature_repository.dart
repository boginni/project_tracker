import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/feature_map_entity.dart';

abstract interface class FeatureRepository {
  Future<Result<FeatureMapEntity>> getFeatureMap();
}
