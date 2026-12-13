import '../../../domain/repositories/feature_repository.dart';
import 'feature_graph_node_kind_enum.dart';
import '../entities/feature_graph_selection_entity.dart';
import 'features_store.dart';

class FeaturesController {
  final FeatureRepository repository;
  final FeaturesStore store;

  const FeaturesController(
    this.repository, {
    required this.store,
  });

  Future<void> init() async {
    if (store.state is FeaturesStoreInitialState) {
      store.state = FeaturesStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = FeaturesStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getFeatureMap();

    if (result.isFailure) {
      store.state = FeaturesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = result.success.isEmpty
        ? FeaturesStoreState.empty()
        : FeaturesStoreState.success(result.success);
  }

  void select(FeatureGraphNodeKindEnum kind, String id) {
    final selection = FeatureGraphSelectionEntity(kind: kind, id: id);

    store.selection = store.selection == selection ? null : selection;
  }

  void clearSelection() {
    store.selection = null;
  }
}
