import '../../../domain/repositories/harness_history_repository.dart';
import 'commit_store.dart';
import 'versions_store.dart';

class VersionsController {
  final HarnessHistoryRepository repository;
  final VersionsStore store;
  final CommitStore commitStore;

  const VersionsController(
    this.repository, {
    required this.store,
    required this.commitStore,
  });

  Future<void> init() async {
    if (store.state is VersionsStoreInitialState) {
      store.state = VersionsStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = VersionsStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getHistory();

    if (result.isFailure) {
      store.state = VersionsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = VersionsStoreState.success(result.success);
  }

  void toggleFile(String path) {
    final expanded = {...store.expandedPaths};

    if (!expanded.remove(path)) {
      expanded.add(path);
    }

    store.expandedPaths = expanded;
  }

  Future<void> commit() async {
    if (!(commitStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    commitStore.state = CommitStoreState.committing();

    final result = await repository.commit(
      commitStore.messageController.text,
    );

    if (result.isFailure) {
      commitStore.state = CommitStoreState.failure(result.failure);
      result.failure.throwError();
    }

    commitStore.messageController.clear();
    commitStore.state = CommitStoreState.idle();
    store.expandedPaths = {};
    await refresh();
  }
}
