import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../agents/controllers/agents_controller.dart';
import '../../features/controllers/features_controller.dart';
import '../../harness/controllers/harness_controller.dart';
import '../../projects/controllers/projects_controller.dart';
import '../../principles/controllers/principles_controller.dart';
import '../../proposals/controllers/proposals_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../syncs/controllers/syncs_controller.dart';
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
  final FeaturesController featuresController;
  final PrinciplesController principlesController;
  final ProposalsController proposalsController;
  final SyncsController syncsController;
  final VersionsController versionsController;
  final SettingsController settingsController;
  final TerminalController terminalController;

  const ShellController(
    this.watchRepository, {
    required this.store,
    required this.agentsController,
    required this.projectsController,
    required this.harnessController,
    required this.featuresController,
    required this.principlesController,
    required this.proposalsController,
    required this.syncsController,
    required this.versionsController,
    required this.settingsController,
    required this.terminalController,
  });

  void init() {
    store.open(store.tab);
    startWatchingChanges();
  }

  void selectTab(ShellTabEnum tab) {
    store
      ..tab = tab
      ..open(tab);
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
    final openedTabs = store.openedTabs;

    await Future.wait([
      if (openedTabs.contains(ShellTabEnum.projects))
        projectsController.refresh(),
      if (openedTabs.contains(ShellTabEnum.harness))
        harnessController.refresh(),
      if (openedTabs.contains(ShellTabEnum.principles))
        principlesController.refresh(),
      if (openedTabs.contains(ShellTabEnum.proposals))
        proposalsController.refresh(),
      if (openedTabs.contains(ShellTabEnum.syncs)) syncsController.refresh(),
      if (store.tab == ShellTabEnum.versions) versionsController.refresh(),
      if (store.tab == ShellTabEnum.features) featuresController.refresh(),
    ]);
  }
}
