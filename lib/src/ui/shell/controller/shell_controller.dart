import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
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
import '../../workspaces/controllers/workspaces_controller.dart';
import 'shell_rail_destination_enum.dart';
import 'shell_store.dart';
import 'shell_tab_enum.dart';

class ShellController {
  final TrackerWatchRepository watchRepository;
  final Settings settings;
  final ShellStore store;
  final AgentsController agentsController;
  final ProjectsController projectsController;
  final WorkspacesController workspacesController;
  final HarnessController harnessController;
  final FeaturesController featuresController;
  final PrinciplesController principlesController;
  final ProposalsController proposalsController;
  final SyncsController syncsController;
  final VersionsController versionsController;
  final SettingsController settingsController;
  final TerminalController terminalController;

  const ShellController(
    this.watchRepository,
    this.settings, {
    required this.store,
    required this.agentsController,
    required this.projectsController,
    required this.workspacesController,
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
    selectTab(store.tab);
    startWatchingChanges();
  }

  void selectTab(ShellTabEnum tab) {
    if (tab.destination == ShellRailDestinationEnum.others) {
      store.lastOtherTab = tab;
    }

    store
      ..tab = tab
      ..open(tab);
  }

  void selectDestination(ShellRailDestinationEnum destination) {
    selectTab(switch (destination) {
      ShellRailDestinationEnum.projects => ShellTabEnum.projects,
      ShellRailDestinationEnum.agents => ShellTabEnum.agents,
      ShellRailDestinationEnum.others => store.lastOtherTab,
    });
  }

  void toggleTerminals() {
    terminalController.togglePanel();
  }

  void startWatchingChanges() {
    store.changesSubscription ??= watchRepository.watchChanges().listen(
      onChanges,
    );
    store.openProjectsSubscription ??= settings
        .watch(ProjectTrackerSettings.openProjects)
        .listen(onOpenProjects);
  }

  void stopWatchingChanges() {
    unawaited(store.changesSubscription?.cancel());
    unawaited(store.openProjectsSubscription?.cancel());
    store
      ..changesSubscription = null
      ..openProjectsSubscription = null;
  }

  /// Opening a project, from anywhere in the shell, shows it on the agents page.
  void onOpenProjects(List<String> names) {
    final knownNames = store.openProjectNames;
    final hasNewProject =
        knownNames != null && names.any((name) => !knownNames.contains(name));

    store.openProjectNames = names.toSet();

    if (hasNewProject) {
      selectTab(ShellTabEnum.agents);
    }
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
      if (openedTabs.contains(ShellTabEnum.workspaces))
        workspacesController.refresh(),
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
