import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/entities/sync_project_entity.dart';
import '../../../domain/dto/params/request_sync_refactors_params_entity.dart';
import '../../../domain/dto/params/sync_project_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/sync_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'sync_detail_store.dart';

class SyncDetailController {
  final SyncRepository repository;
  final TrackerWatchRepository watchRepository;
  final DesktopRepository desktopRepository;
  final String? id;
  final SyncDetailStore store;
  final TerminalController terminalController;

  const SyncDetailController(
    this.repository,
    this.watchRepository,
    this.desktopRepository, {
    required this.id,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is SyncDetailStoreInitialState) {
      store.state = SyncDetailStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = SyncDetailStoreState.loading();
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
    final id = this.id;

    if (id == null || id.isEmpty) {
      final failure = SyncNotFoundFailure('', StackTrace.current);

      store.state = SyncDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getSyncDetail(id);

    if (result.isFailure) {
      store.state = SyncDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  void _showDetail(SyncDetailEntity detail) {
    for (final syncProject in detail.projects) {
      if (syncProject.claudeMdSuggestion != null) {
        store.claudeMdDiffControllers.putIfAbsent(
          syncProject.project.name,
          MarkdownDiffStore.new,
        );
      }
    }

    store.state = SyncDetailStoreState.success(detail);
  }

  Future<void> applyClaudeMd(String project) async {
    final id = this.id;

    if (id == null) {
      return;
    }

    final result = await repository.applyClaudeMdSuggestion(
      SyncProjectParamsEntity(syncId: id, project: project),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  Future<void> discardClaudeMd(String project) async {
    final id = this.id;

    if (id == null) {
      return;
    }

    final result = await repository.discardClaudeMdSuggestion(
      SyncProjectParamsEntity(syncId: id, project: project),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  void toggleAgentExpanded(String targetId) {
    final expanded = {...store.expandedAgents};

    if (expanded.remove(targetId) == false) {
      expanded.add(targetId);
    }

    store.expandedAgents = expanded;
  }

  void toggleProcedureExpanded() {
    store.isProcedureExpanded = !store.isProcedureExpanded;
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void toggleExpanded(String project) {
    final expanded = {...store.expandedProjects};

    if (expanded.remove(project) == false) {
      expanded.add(project);
    }

    store.expandedProjects = expanded;
  }

  void toggleRefactor(String project) {
    final selection = {...store.refactorSelection};

    if (selection.remove(project) == false) {
      selection.add(project);
    }

    store.refactorSelection = selection;
  }

  void toggleAllRefactors() {
    if (store.state case SyncDetailStoreSuccessState(:final detail)) {
      final names = {
        for (final syncProject in detail.projects)
          if (syncProject.report?.needsRefactor ?? false)
            syncProject.project.name,
      };

      store.refactorSelection = store.refactorSelection.containsAll(names)
          ? {}
          : names;
    }
  }

  Future<void> startRefactors({required String title}) async {
    final id = this.id;
    final selection = store.refactorSelection;

    if (id == null || selection.isEmpty) {
      return;
    }

    final result = await repository.requestRefactors(
      RequestSyncRefactorsParamsEntity(
        syncId: id,
        projects: selection.toList(),
      ),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    final detail = result.success;

    store.refactorSelection = {};
    store.state = SyncDetailStoreState.success(detail);

    for (final syncProject in detail.projects) {
      if (selection.contains(syncProject.project.name)) {
        await terminalController.openClaude(
          title: '${syncProject.project.name} · $title',
          workingDirectory: syncProject.project.path,
          prompt: refactorPrompt(detail, syncProject),
        );
      }
    }
  }

  static String refactorPrompt(
    SyncDetailEntity detail,
    SyncProjectEntity syncProject,
  ) {
    return 'Refactor this project from its harness sync report '
        '(${syncProject.reportFilePath}, sync ${detail.sync.id}). You run '
        'unattended: nobody reads your messages or answers questions, so '
        'never stop to ask. Fix the deviations marked "major", and "minor" '
        'ones when the fix is cheap and safe; leave the ones marked "fine" '
        'or already "fixed". Find every case yourself: the report may be '
        'stale, and a deviation that is gone needs nothing. When a fix is '
        'risky or you are seriously unsure, leave that code and say so in '
        "the summary. Follow this project's CLAUDE.md and verify with the "
        'analyzer and the tests. Then update only these fields of that '
        'report: "refactorStatus" ("done" or "failed"), "refactorSummary" '
        '(one or two lines: what changed, what was left and why) and '
        '"updatedAt" (ISO 8601 now). Never commit.';
  }
}
