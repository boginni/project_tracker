import '../../../domain/repositories/workspace_repository.dart';
import 'workspaces_store.dart';

class WorkspacesController {
  final WorkspaceRepository repository;
  final WorkspacesStore store;

  const WorkspacesController(this.repository, {required this.store});

  Future<void> init() async {
    if (store.state is WorkspacesStoreInitialState) {
      store.state = WorkspacesStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = WorkspacesStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getWorkspaces();

    if (result.isFailure) {
      store.state = WorkspacesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = result.success.isEmpty
        ? WorkspacesStoreState.empty()
        : WorkspacesStoreState.success(result.success);
  }
}
