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

    if (expanded.remove(path) == false) {
      expanded.add(path);
    }

    store.expandedPaths = expanded;
  }

  Future<void> commit() async {
    if (commitStore.formKey.currentState?.validate() != true) {
      return;
    }

    commitStore.isCommitting = true;
    commitStore.failure = null;

    final result = await repository.commit(
      commitStore.messageController.text,
    );

    if (result.isFailure) {
      commitStore.isCommitting = false;
      commitStore.failure = result.failure;
      result.failure.throwError();
    }

    commitStore.messageController.clear();
    commitStore.isCommitting = false;
    store.expandedPaths = {};
    await refresh();
  }
}
