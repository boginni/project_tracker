import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../../domain/repositories/workspace_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'workspace_dispatch_store.dart';

/// App-wide: whenever `tracker/` changes, starts the workspace tasks that can
/// start, whatever page is open.
class WorkspaceDispatchController {
  final WorkspaceRepository repository;
  final TrackerWatchRepository watchRepository;
  final WorkspaceDispatchStore store;
  final TerminalController terminalController;

  const WorkspaceDispatchController(
    this.repository,
    this.watchRepository, {
    required this.store,
    required this.terminalController,
  });

  void start() {
    store.changesSubscription ??= watchRepository.watchChanges().listen(
      onChanges,
    );
    unawaited(dispatch());
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(dispatch());
  }

  Future<void> dispatch() async {
    if (store.isDispatching) {
      store.hasPendingDispatch = true;
      return;
    }

    store
      ..isDispatching = true
      ..hasPendingDispatch = false;

    try {
      final result = await repository.startReadyTasks();

      if (result.isFailure) {
        result.failure.throwError();
      }

      for (final agent in result.success) {
        final brief = agent.brief;

        await terminalController.openClaude(
          title: agent.name,
          workingDirectory: brief.workingDirectory,
          addDirectories: brief.addDirectories,
          prompt: brief.prompt,
          sessionId: brief.sessionId,
        );
      }
    } finally {
      store.isDispatching = false;
    }

    if (store.hasPendingDispatch) {
      await dispatch();
    }
  }
}
