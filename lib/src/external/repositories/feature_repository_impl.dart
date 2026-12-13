import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/feature_map_entity.dart';
import '../../domain/repositories/feature_repository.dart';
import '../datasources/feature_map_datasource.dart';

class FeatureRepositoryImpl implements FeatureRepository {
  final FeatureMapDatasource featureMapDatasource;

  const FeatureRepositoryImpl(
    this.featureMapDatasource,
  );

  @override
  Future<Result<FeatureMapEntity>> getFeatureMap() async {
    try {
      return Result.success(
        await featureMapDatasource.getFeatureMap(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
