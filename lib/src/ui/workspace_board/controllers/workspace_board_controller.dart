import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/params/add_story_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../../domain/repositories/workspace_repository.dart';
import 'add_story_store.dart';
import 'workspace_board_store.dart';

class WorkspaceBoardController {
  final WorkspaceRepository repository;
  final DesktopRepository desktopRepository;
  final TrackerWatchRepository watchRepository;
  final String? id;
  final WorkspaceBoardStore store;
  final AddStoryStore addStoryStore;

  const WorkspaceBoardController(
    this.repository,
    this.desktopRepository,
    this.watchRepository, {
    required this.id,
    required this.store,
    required this.addStoryStore,
  });

  Future<void> init() async {
    if (store.state is WorkspaceBoardStoreInitialState) {
      store.state = WorkspaceBoardStoreState.loading();
      await refresh();
    }
  }

  void startWatchingChanges() {
    store.changesSubscription ??= watchRepository.watchChanges().listen(
      onChanges,
    );
  }

  void stopWatchingChanges() {
    unawaited(store.changesSubscription?.cancel());
    store.changesSubscription = null;
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(refresh());
  }

  Future<void> retry() async {
    store.state = WorkspaceBoardStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final id = this.id;

    if (id == null || id.isEmpty) {
      final failure = WorkspaceNotFoundFailure('', StackTrace.current);

      store.state = WorkspaceBoardStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getBoard(id);

    if (result.isFailure) {
      store.state = WorkspaceBoardStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WorkspaceBoardStoreState.success(result.success);
  }

  void startAddingStory() {
    addStoryStore.titleController.clear();
    addStoryStore.requestController.clear();
    addStoryStore.isSubmitting = false;
    addStoryStore.failure = null;
    addStoryStore.addedStoryId = null;
  }

  Future<void> addStory() async {
    final id = this.id;

    if (id == null ||
        !(addStoryStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    addStoryStore.isSubmitting = true;
    addStoryStore.failure = null;

    final result = await repository.addStory(
      AddStoryParamsEntity(
        workspaceId: id,
        title: addStoryStore.titleController.text,
        request: addStoryStore.requestController.text,
      ),
    );

    if (result.isFailure) {
      addStoryStore.isSubmitting = false;
      addStoryStore.failure = result.failure;
      result.failure.throwError();
    }

    addStoryStore.isSubmitting = false;
    addStoryStore.addedStoryId = result.success.id;
    await refresh();
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
