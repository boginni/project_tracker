import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/harness_tree_entity.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../datasources/harness_tree_datasource.dart';

class HarnessLayerRepositoryImpl implements HarnessLayerRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final HarnessTreeDatasource treeDatasource;

  const HarnessLayerRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
    this.treeDatasource,
  );

  @override
  Future<Result<HarnessTreeEntity>> getTree() async {
    try {
      return Result.success(
        await treeDatasource.readTree(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
