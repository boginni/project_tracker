import 'dart:async';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/repositories/agent_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import '../../terminal/controllers/terminal_session.dart';
import 'agents_store.dart';
import 'agents_view_mode_enum.dart';

class AgentsController {
  final AgentRepository repository;
  final AgentsStore store;
  final TerminalController terminalController;

  const AgentsController(
    this.repository, {
    required this.store,
    required this.terminalController,
  });

  void init() {
    if (store.subscription != null) {
      return;
    }

    store.state = AgentsStoreState.loading();
    store.subscription = repository.watchOverview().listen((result) {
      if (result.isFailure) {
        store.state = AgentsStoreState.failure(result.failure);
        result.failure.throwError();
      }

      store.state = AgentsStoreState.success(result.success);
    });
  }

  Future<void> retry() async {
    await store.subscription?.cancel();
    store.subscription = null;
    init();
  }

  void setViewMode(AgentsViewModeEnum mode) {
    store.viewMode = mode;
  }

  TerminalSession? terminalSessionOf(AgentEntity agent) {
    final parentPid = agent.session.parentPid;

    return terminalController.store.sessions
        .where((session) => session.process.pid == parentPid)
        .firstOrNull;
  }

  bool isShownInPanel(TerminalSession session) {
    return terminalController.store.isOpen &&
        terminalController.store.activeSessionId == session.id;
  }

  void openInPanel(TerminalSession session) {
    terminalController.showSession(session.id);
  }

  Future<void> closeSession(TerminalSession session) {
    return terminalController.closeSession(session.id);
  }
}
