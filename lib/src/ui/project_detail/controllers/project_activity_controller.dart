import 'package:app_terminal/app_terminal.dart';
import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/dto/entities/project_activity_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/project_activity_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'project_activity_store.dart';

class ProjectActivityController {
  final ProjectActivityRepository repository;
  final String? name;
  final ProjectActivityStore store;
  final TerminalController terminalController;

  const ProjectActivityController(
    this.repository, {
    required this.name,
    required this.store,
    required this.terminalController,
  });

  void init() {
    final name = this.name;

    if (store.state is! ProjectActivityStoreInitialState) {
      startWatching();
      return;
    }

    if (name == null || name.isEmpty) {
      final failure = ProjectNotFoundFailure('', StackTrace.current);

      store.state = ProjectActivityStoreState.failure(failure);
      failure.throwError();
    }

    store.state = ProjectActivityStoreState.loading();
    startWatching();
  }

  void startWatching() {
    final name = this.name;

    if (name == null || name.isEmpty) {
      return;
    }

    store.subscription ??= repository.watchWorkspace(name).listen(onWorkspace);
  }

  void stopWatching() {
    unawaited(store.subscription?.cancel());
    store.subscription = null;
  }

  void retry() {
    stopWatching();
    store.state = ProjectActivityStoreState.loading();
    startWatching();
  }

  void onWorkspace(Result<ProjectActivityEntity> result) {
    if (result.isFailure) {
      store.state = ProjectActivityStoreState.failure(result.failure);
      stopWatching();
      result.failure.throwError();
    }

    store.state = ProjectActivityStoreState.success(result.success);
  }

  void togglePath(String path) {
    final expanded = {...store.expandedPaths};

    if (expanded.remove(path) == false) {
      expanded.add(path);
    }

    store.expandedPaths = expanded;
  }

  void toggleFolder(String folder) {
    final collapsed = {...store.collapsedFolders};

    if (collapsed.remove(folder) == false) {
      collapsed.add(folder);
    }

    store.collapsedFolders = collapsed;
  }

  void toggleShowsFolders() {
    store.showsFolders = !store.showsFolders;
  }

  void toggleShowsAgentRuns() {
    store.showsAgentRuns = !store.showsAgentRuns;
  }

  TerminalSession? terminalSessionOf(ProjectSessionEntity session) {
    final parentPid = session.parentPid;

    if (parentPid == null) {
      return null;
    }

    return terminalController.store.sessions
        .where((terminal) => terminal.process.pid == parentPid)
        .firstOrNull;
  }

  String? chatIdOf(ProjectSessionEntity session) => terminalController
      .store
      .tabs
      .where((chat) => chat.sessionId == session.sessionId)
      .firstOrNull
      ?.id;

  Set<String> sessionsShownInApp(List<ProjectSessionEntity> sessions) => {
    for (final session in sessions)
      if (terminalSessionOf(session) != null || chatIdOf(session) != null)
        session.sessionId,
  };

  void showSession(ProjectSessionEntity session) {
    if (terminalSessionOf(session) case final terminal?) {
      terminalController.showSession(terminal.id);
    } else if (chatIdOf(session) case final chatId?) {
      terminalController.showSession(chatId);
    }
  }

  Future<void> resumeSession(ProjectSessionEntity session) async {
    if (store.state case ProjectActivityStoreSuccessState(:final workspace)) {
      await terminalController.openChat(
        title: '${workspace.project.name} · ${session.title}',
        workingDirectory: workspace.project.path,
        resumeSessionId: session.sessionId,
      );
    }
  }
}
