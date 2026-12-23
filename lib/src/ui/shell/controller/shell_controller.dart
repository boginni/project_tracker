import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import '../../agents/controllers/agents_controller.dart';
import '../../projects/controllers/projects_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../terminal/controllers/terminal_controller.dart';
import '../../wakatime/controllers/wakatime_controller.dart';
import 'shell_rail_destination_enum.dart';
import 'shell_store.dart';
import 'shell_tab_enum.dart';

class ShellController {
  final TrackerWatchRepository watchRepository;
  final Settings settings;
  final ShellStore store;
  final AgentsController agentsController;
  final ProjectsController projectsController;
  final WakaTimeController wakaTimeController;
  final SettingsController settingsController;
  final TerminalController terminalController;

  const ShellController(
    this.watchRepository,
    this.settings, {
    required this.store,
    required this.agentsController,
    required this.projectsController,
    required this.wakaTimeController,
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
    ]);
  }
}
