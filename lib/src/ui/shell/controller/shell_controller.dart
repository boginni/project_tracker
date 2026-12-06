import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../harness/controllers/harness_controller.dart';
import '../../projects/controllers/projects_controller.dart';
import '../../rules/controllers/rules_controller.dart';
import '../../terminal/controllers/terminal_controller.dart';
import '../../versions/controllers/versions_controller.dart';
import 'shell_store.dart';
import 'shell_tab_enum.dart';

class ShellController {
  final TrackerWatchRepository watchRepository;
  final ShellStore store;
  final ProjectsController projectsController;
  final HarnessController harnessController;
  final RulesController rulesController;
  final VersionsController versionsController;
  final TerminalController terminalController;

  const ShellController(
    this.watchRepository, {
    required this.store,
    required this.projectsController,
    required this.harnessController,
    required this.rulesController,
    required this.versionsController,
    required this.terminalController,
  });

  void selectTab(ShellTab tab) {
    store.tab = tab;
  }

  void toggleTerminals() {
    terminalController.togglePanel();
  }

  Stream<Result<void>> watchChanges() => watchRepository.watchChanges();

  Future<void> refresh() async {
    await Future.wait([
      projectsController.refresh(),
      harnessController.refresh(),
      rulesController.refresh(),
      if (store.tab == ShellTab.versions) versionsController.refresh(),
    ]);
  }
}
