import '../../../domain/dto/entities/git_remote_entity.dart';
import '../../../domain/repositories/git_remote_repository.dart';
import 'git_remotes_store.dart';

class GitRemotesController {
  const GitRemotesController(this.repository, {required this.store});

  final GitRemoteRepository repository;
  final GitRemotesStore store;

  /// Loads the remotes of [name] at [path], with an empty form.
  Future<void> open({required String name, required String path}) async {
    store.projectName = name;
    store.projectPath = path;
    cancelEditing();
    store.state = GitRemotesStoreState.loading();

    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getRemotes(store.projectPath);

    if (result.isFailure) {
      store.state = GitRemotesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final remotes = result.success;

    store.state = remotes.isEmpty
        ? GitRemotesStoreState.empty()
        : GitRemotesStoreState.success(remotes);
  }

  void startEditing(GitRemoteEntity remote) {
    store.editingName = remote.name;
    store.nameController.text = remote.name;
    store.urlController.text = remote.url;
    store.failure = null;
  }

  void cancelEditing() {
    store.editingName = null;
    store.nameController.clear();
    store.urlController.clear();
    store.failure = null;
  }

  Future<void> submit() async {
    final isValid = store.formKey.currentState?.validate() ?? false;

    if (isValid == false) {
      return;
    }

    final remote = GitRemoteEntity(
      name: store.nameController.text.trim(),
      url: store.urlController.text.trim(),
    );
    final editingName = store.editingName;

    store.isSubmitting = true;

    final result = editingName == null
        ? await repository.addRemote(store.projectPath, remote)
        : await repository.updateRemote(store.projectPath, editingName, remote);

    store.isSubmitting = false;

    if (result.isFailure) {
      store.failure = result.failure;

      return;
    }

    cancelEditing();
    await refresh();
  }

  Future<void> remove(GitRemoteEntity remote) async {
    final result = await repository.removeRemote(
      store.projectPath,
      remote.name,
    );

    if (result.isFailure) {
      store.failure = result.failure;

      return;
    }

    if (store.editingName == remote.name) {
      cancelEditing();
    }

    await refresh();
  }
}
