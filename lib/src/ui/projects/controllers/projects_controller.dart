import '../../account_projects/controllers/account_projects_controller.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../secrets/controllers/secrets_controller.dart';
import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/clone_progress_entity.dart';
import '../../../domain/dto/entities/project_overview_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/account_project_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/repositories/project_run_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import '../../group_detail/group_detail_route.dart';
import '../../project_detail/project_detail_route.dart';
import '../../broadcast/controllers/broadcast_controller.dart';
import '../../git/agent_commit_prompt.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'project_creation_controller.dart';
import 'projects_store.dart';

class ProjectsController {
  final ProjectRepository repository;
  final GitOperationsRepository gitRepository;
  final ProjectRunRepository runRepository;
  final Settings settings;
  final AccountProjectRepository accountRepository;
  final ProjectsStore store;
  final ProjectCreationController creationController;
  final QuickCommitController quickCommitController;
  final CommitReviewController commitReviewController;
  final PushReviewController pushReviewController;
  final TerminalController terminalController;
  final BroadcastController broadcastController;
  final AccountProjectsController accountProjectsController;
  final SecretsController secretsController;
  final String? initialProject;

  const ProjectsController(
    this.repository,
    this.gitRepository,
    this.runRepository,
    this.settings,
    this.accountRepository, {
    required this.store,
    required this.creationController,
    required this.quickCommitController,
    required this.commitReviewController,
    required this.pushReviewController,
    required this.terminalController,
    required this.broadcastController,
    required this.accountProjectsController,
    required this.secretsController,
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
    store.lockedProjectsSubscription ??= settings
        .watch(ProjectTrackerSettings.lockedProjects)
        .listen(onLockedProjects);
  }

  void stopPolling() {
    unawaited(store.pollSubscription?.cancel());
    unawaited(store.lockedProjectsSubscription?.cancel());
    store
      ..pollSubscription = null
      ..lockedProjectsSubscription = null;
  }

  /// A project locked while selected leaves the selection at once.
  void onLockedProjects(List<String> names) {
    store
      ..lockedNames = names.toSet()
      ..selection = store.selection.difference(names.toSet());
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
    store.currentGroup = null;
    store.currentProject = name;
  }

  void selectGroup(String groupId) {
    store.detailRoutes.putIfAbsent(
      ProjectsStore.groupDetailKeyOf(groupId),
      () => GroupDetailRoute(id: groupId),
    );
    store.currentProject = null;
    store.currentGroup = groupId;
  }

  void toggleSection(String title) {
    final collapsed = {...store.collapsedSections};

    if (collapsed.remove(title) == false) {
      collapsed.add(title);
    }

    store.collapsedSections = collapsed;
  }

  void toggleOpenSessionsFilter() {
    store.showsOnlyOpenSessions = !store.showsOnlyOpenSessions;
  }

  void toggleSelection(String name) {
    if (store.lockedNames.contains(name)) {
      return;
    }

    final selection = {...store.selection};

    if (selection.remove(name) == false) {
      selection.add(name);
    }

    store.selection = selection;
  }

  void toggleGroupSelection(List<String> groupNames) {
    final names = [
      for (final name in groupNames)
        if (store.lockedNames.contains(name) == false) name,
    ];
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
    final result = await gitRepository.fetch(store.selectedRepositories);

    store.isBusy = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.gitResults = result.success;
    await refresh();
  }

  Future<void> cloneSelected({required String noRemoteMessage}) async {
    store
      ..isBusy = true
      ..gitResults = []
      ..cloneFailure = null
      ..cloneProgress = const CloneProgressEntity();

    final progressStream = accountRepository.cloneTrackedProjects(
      store.selection.toList(),
    );

    await for (final result in progressStream) {
      if (result.isFailure) {
        _showCloneFailure(result.failure);

        return;
      }

      store.cloneProgress = result.success;
    }

    final progress = store.cloneProgress;

    store.isBusy = false;

    if (progress == null || progress.hasNothingToClone) {
      return;
    }

    store
      ..cloneProgress = null
      ..gitResults = [
        for (final cloneResult in progress.results)
          cloneResult.isSuccess || cloneResult.output.isNotEmpty
              ? cloneResult
              : GitActionResultEntity(
                  repository: cloneResult.repository,
                  isSuccess: false,
                  output: noRemoteMessage,
                ),
      ];
    await refresh();
  }

  void dismissClone() {
    store
      ..cloneProgress = null
      ..cloneFailure = null;
  }

  /// Being signed out or having no account set up is explained on the page,
  /// not reported.
  void _showCloneFailure(Failure failure) {
    store
      ..isBusy = false
      ..cloneProgress = null
      ..cloneFailure = failure;

    final isExpected =
        failure is SignedOutFailure || failure is AccountNotConfiguredFailure;

    if (isExpected == false) {
      failure.throwError();
    }
  }

  Future<void> commitSelectedWithClaude({required String title}) async {
    final names = store.selection.toList();

    if (store.state case ProjectsStoreSuccessState(:final projects)) {
      for (final overview in projects) {
        if (names.contains(overview.project.name)) {
          await terminalController.openAgentTerminal(
            title: '${overview.project.name} · $title',
            workingDirectory: overview.project.path,
            prompt: agentCommitPrompt,
          );
        }
      }
    }
  }

  /// Those already open stay as they are.
  void openSelectedInAgents() {
    final openNames = settings.get(ProjectTrackerSettings.openProjects);

    settings.set(ProjectTrackerSettings.openProjects, [
      ...openNames,

      for (final name in store.selection)
        if (openNames.contains(name) == false) name,
    ]);
  }

  /// Opens the broadcast in the agents drawer with the selected projects ticked.
  Future<void> broadcastToSelected() async {
    final paths = <String>{};

    if (store.state case ProjectsStoreSuccessState(:final projects)) {
      for (final overview in projects) {
        if (store.selection.contains(overview.project.name)) {
          paths.add(overview.project.path);
        }
      }
    }

    await broadcastController.open(selectedPaths: paths);
  }

  Future<void> openSecretsOfSelected() async {
    final projects = [
      for (final repository in store.selectedRepositories)
        ProjectIdentityEntity(name: repository.name, path: repository.path),
    ];

    await secretsController.open(projects, isBulk: true);
  }

  void startQuickCommit() {
    quickCommitController.start(store.selectedRepositories);
  }

  Future<void> startCommitReview() async {
    await commitReviewController.start(store.selectedRepositories);
  }

  Future<void> startPushReview() async {
    await pushReviewController.start(store.selectedRepositories);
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
