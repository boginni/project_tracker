import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../agents/controllers/agents_controller.dart';
import '../../harness/controllers/harness_controller.dart';
import '../../projects/controllers/projects_controller.dart';
import '../../proposals/controllers/proposals_controller.dart';
import '../../rules/controllers/rules_controller.dart';
import '../../terminal/controllers/terminal_controller.dart';
import '../../versions/controllers/versions_controller.dart';
import 'shell_store.dart';
import 'shell_tab_enum.dart';

class ShellController {
  final TrackerWatchRepository watchRepository;
  final ShellStore store;
  final AgentsController agentsController;
  final ProjectsController projectsController;
  final HarnessController harnessController;
  final RulesController rulesController;
  final ProposalsController proposalsController;
  final VersionsController versionsController;
  final TerminalController terminalController;

  const ShellController(
    this.watchRepository, {
    required this.store,
    required this.agentsController,
    required this.projectsController,
    required this.harnessController,
    required this.rulesController,
    required this.proposalsController,
    required this.versionsController,
    required this.terminalController,
  });

  void selectTab(ShellTabEnum tab) {
    store.tab = tab;
  }

  void toggleTerminals() {
    terminalController.togglePanel();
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
    await Future.wait([
      projectsController.refresh(),
      harnessController.refresh(),
      rulesController.refresh(),
      proposalsController.refresh(),
      if (store.tab == ShellTabEnum.versions) versionsController.refresh(),
    ]);
  }
}
