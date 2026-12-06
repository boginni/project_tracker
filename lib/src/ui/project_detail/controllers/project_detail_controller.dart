import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/params/set_project_parent_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'project_detail_store.dart';

class ProjectDetailController {
  final ProjectRepository repository;
  final TrackerWatchRepository watchRepository;
  final DesktopRepository desktopRepository;
  final String? name;
  final ProjectDetailStore store;
  final TerminalController terminalController;

  const ProjectDetailController(
    this.repository,
    this.watchRepository,
    this.desktopRepository, {
    required this.name,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is ProjectDetailStoreInitialState) {
      store.state = ProjectDetailStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = ProjectDetailStoreState.loading();
    await refresh();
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

  Future<void> refresh() async {
    if (store.state is ProjectDetailStoreRemovedState) {
      return;
    }

    final name = this.name;

    if (name == null || name.isEmpty) {
      final failure = ProjectNotFoundFailure('', StackTrace.current);
      store.state = ProjectDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getProjectDetail(name);

    if (result.isFailure) {
      store.state = ProjectDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = ProjectDetailStoreState.success(result.success);
  }

  Future<void> openTerminal({required String title}) async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      await terminalController.openSession(
        title: '${detail.project.name} · $title',
        workingDirectory: detail.project.path,
      );
    }
  }

  Future<void> openClaude({required String title}) async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      await terminalController.openClaude(
        title: '${detail.project.name} · $title',
        workingDirectory: detail.project.path,
      );
    }
  }

  Future<void> setParent({String? setupId, String? groupId}) async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await repository.setProjectParent(
      SetProjectParentParamsEntity(
        projectName: name,
        setupId: setupId,
        groupId: groupId,
      ),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> openInAndroidStudio() async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      final result = await desktopRepository.openInAndroidStudio(
        detail.project.path,
      );

      if (result.isFailure) {
        result.failure.throwError();
      }
    }
  }

  Future<void> removeProject() async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await repository.removeProject(name);

    if (result.isFailure) {
      store.state = ProjectDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = ProjectDetailStoreState.removed();
  }
}
