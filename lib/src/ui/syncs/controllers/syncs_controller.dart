import '../../../domain/repositories/sync_repository.dart';
import 'syncs_store.dart';

class SyncsController {
  final SyncRepository repository;
  final SyncsStore store;

  const SyncsController(
    this.repository, {
    required this.store,
  });

  Future<void> init() async {
    if (store.state is SyncsStoreInitialState) {
      store.state = SyncsStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = SyncsStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getSyncs();

    if (result.isFailure) {
      store.state = SyncsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = result.success.isEmpty
        ? SyncsStoreState.empty()
        : SyncsStoreState.success(result.success);
  }
}
