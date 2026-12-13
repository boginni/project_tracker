import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import '../../../domain/repositories/project_git_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/repositories/project_run_repository.dart';
import '../../project_detail/project_detail_route.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'commit_review_store.dart';
import 'project_creation_controller.dart';
import 'projects_store.dart';
import 'quick_commit_store.dart';

const _commitPrompt =
    'Commit the uncommitted work in this repository. Read git status and '
    'the diff; group clearly separate changes into separate commits, each '
    "with a short message in the style of this repository's history. "
    'Leave out anything that looks unintended (secrets, build output, '
    'stray files) and tell me what you left. Do not push. Keep your '
    'messages short.';

class ProjectsController {
  final ProjectRepository repository;
  final ProjectGitRepository gitRepository;
  final ProjectRunRepository runRepository;
  final ProjectsStore store;
  final ProjectCreationController creationController;
  final QuickCommitStore quickCommitStore;
  final CommitReviewStore commitReviewStore;
  final TerminalController terminalController;
  final String? initialProject;

  const ProjectsController(
    this.repository,
    this.gitRepository,
    this.runRepository, {
    required this.store,
    required this.creationController,
    required this.quickCommitStore,
    required this.commitReviewStore,
    required this.terminalController,
    this.initialProject,
  });

  Future<void> init() async {
    if (store.state is ProjectsStoreInitialState) {
      store.state = ProjectsStoreState.loading();

      if (initialProject case final name? when name.isNotEmpty) {
        selectProject(name);
      }

      await loadDefaultDevice();
      await refresh();
    }

    store.pollSubscription ??= repository.watchOverviews().listen(onOverviews);
  }

  void stopPolling() {
    unawaited(store.pollSubscription?.cancel());
    store.pollSubscription = null;
  }

  void onOverviews(Result<List<ProjectOverviewEntity>> result) {
    if (result.isFailure) {
      store.state = ProjectsStoreState.failure(result.failure);
      stopPolling();
      result.failure.throwError();
    }

    if (result.success.isEmpty) {
      store.state = ProjectsStoreState.empty();
      return;
    }

    store.state = ProjectsStoreState.success(result.success);
  }

  void selectProject(String name) {
    store.detailRoutes.putIfAbsent(name, () => ProjectDetailRoute(name: name));
    store.currentProject = name;
  }

  void toggleSelection(String name) {
    final selection = {...store.selection};

    if (!selection.remove(name)) {
      selection.add(name);
    }

    store.selection = selection;
  }

  void toggleGroupSelection(List<String> names) {
    final selection = {...store.selection};

    if (names.every(selection.contains)) {
      selection.removeAll(names);
    } else {
      selection.addAll(names);
    }

    store.selection = selection;
  }

  void clearSelection() {
    store.selection = {};
  }

  void dismissGitResults() {
    store.gitResults = [];
  }

  Future<void> fetchSelected() async {
    store.isBusy = true;
    final result = await gitRepository.fetch(store.selection.toList());

    store.isBusy = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.gitResults = result.success;
    await refresh();
  }

  Future<void> commitSelectedWithClaude({required String title}) async {
    final names = store.selection.toList();

    if (store.state case ProjectsStoreSuccessState(:final projects)) {
      for (final overview in projects) {
        if (names.contains(overview.project.name)) {
          await terminalController.openClaude(
            title: '${overview.project.name} · $title',
            workingDirectory: overview.project.path,
            prompt: _commitPrompt,
          );
        }
      }
    }
  }

  void startQuickCommit() {
    quickCommitStore.messageController.clear();
    quickCommitStore.projectNames = store.selection.toList()..sort();
    quickCommitStore.isSubmitting = false;
    quickCommitStore.results = null;
  }

  Future<void> quickCommit() async {
    if (quickCommitStore.isSubmitting ||
        !(quickCommitStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    final message = quickCommitStore.messageController.text;

    quickCommitStore.isSubmitting = true;
    final result = await gitRepository.commitAll({
      for (final name in quickCommitStore.projectNames) name: message,
    });

    quickCommitStore.isSubmitting = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    quickCommitStore.results = result.success;
    await refresh();
  }

  Future<void> startCommitReview() async {
    for (final controller in commitReviewStore.messageControllers.values) {
      controller.clear();
    }

    commitReviewStore.expandedPaths = {};
    commitReviewStore.results = [];
    commitReviewStore.isCommitting = false;
    await loadCommitReview(store.selection.toList()..sort());
  }

  Future<void> loadCommitReview(List<String> names) async {
    commitReviewStore.state = CommitReviewStoreState.loading();
    final result = await gitRepository.getChanges(names);

    if (result.isFailure) {
      commitReviewStore.state = CommitReviewStoreState.failure(result.failure);
      result.failure.throwError();
    }

    commitReviewStore.state = CommitReviewStoreState.success(result.success);
  }

  void toggleReviewPath(String key) {
    final expanded = {...commitReviewStore.expandedPaths};

    if (!expanded.remove(key)) {
      expanded.add(key);
    }

    commitReviewStore.expandedPaths = expanded;
  }

  Future<void> commitReviewed() async {
    final state = commitReviewStore.state;

    if (commitReviewStore.isCommitting ||
        state is! CommitReviewStoreSuccessState) {
      return;
    }

    final messages = {
      for (final changes in state.changes)
        if (changes.hasChanges)
          changes.project.name: commitReviewStore
              .messageControllerOf(changes.project.name)
              .text,
    };

    commitReviewStore.isCommitting = true;
    final result = await gitRepository.commitAll(messages);

    commitReviewStore.isCommitting = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    for (final committed in result.success.where(
      (result) => result.isSuccess,
    )) {
      commitReviewStore.messageControllerOf(committed.projectName).clear();
    }

    commitReviewStore.results = result.success;
    await loadCommitReview([
      for (final changes in state.changes) changes.project.name,
    ]);
    await refresh();
  }

  Future<void> runSelected({required String title}) async {
    await run(store.selection.toList(), title: title);
  }

  Future<void> run(List<String> names, {required String title}) async {
    final result = await runRepository.runTargets(names);

    if (result.isFailure) {
      result.failure.throwError();
    }

    for (final target in result.success) {
      await terminalController.openSession(
        title: '${target.projectName} · $title (${target.device})',
        workingDirectory: target.path,
        initialCommand: target.command,
        isFlutterRun: true,
      );
    }
  }

  Future<void> loadDefaultDevice() async {
    final result = await runRepository.getSettings();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.defaultDevice = result.success.defaultDevice;
  }

  Future<void> loadDevices() async {
    store.devices = null;
    final result = await runRepository.getDevices();

    if (result.isFailure) {
      store.devices = [];
      result.failure.throwError();
    }

    store.devices = result.success;
  }

  Future<void> setDefaultDevice(String device) async {
    final result = await runRepository.setDefaultDevice(device);

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.defaultDevice = device;
  }

  Future<void> retry() async {
    store.state = ProjectsStoreState.loading();
    await refresh();
    store.pollSubscription ??= repository.watchOverviews().listen(onOverviews);
  }

  Future<void> refresh() async {
    final result = await repository.getProjectOverviews();

    if (result.isFailure) {
      store.state = ProjectsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    if (result.success.isEmpty) {
      store.state = ProjectsStoreState.empty();
      return;
    }

    store.state = ProjectsStoreState.success(result.success);
  }
}
