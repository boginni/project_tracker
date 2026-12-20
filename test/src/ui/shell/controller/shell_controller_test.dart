import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_controller.dart';
import 'package:project_tracker/src/ui/features/controllers/features_controller.dart';
import 'package:project_tracker/src/ui/harness/controllers/harness_controller.dart';
import 'package:project_tracker/src/ui/principles/controllers/principles_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_controller.dart';
import 'package:project_tracker/src/ui/proposals/controllers/proposals_controller.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_controller.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_controller.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_rail_destination_enum.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_store.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_tab_enum.dart';
import 'package:project_tracker/src/ui/syncs/controllers/syncs_controller.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/versions/controllers/versions_controller.dart';
import 'package:project_tracker/src/ui/workspaces/controllers/workspaces_controller.dart';

class _MockWatch extends Mock implements TrackerWatchRepository {}

class _MockAgents extends Mock implements AgentsController {}

class _MockProjects extends Mock implements ProjectsController {}

class _MockWorkspaces extends Mock implements WorkspacesController {}

class _MockHarness extends Mock implements HarnessController {}

class _MockFeatures extends Mock implements FeaturesController {}

class _MockPrinciples extends Mock implements PrinciplesController {}

class _MockProposals extends Mock implements ProposalsController {}

class _MockSyncs extends Mock implements SyncsController {}

class _MockVersions extends Mock implements VersionsController {}

class _MockSettings extends Mock implements SettingsController {}

class _MockTerminal extends Mock implements TerminalController {}

void main() {
  late ShellStore store;
  late ShellController controller;
  late Settings settings;

  setUp(() {
    settings = Settings(
      InMemorySettingsDatasource(),
      plugins: const [ProjectTrackerSettings()],
    );
    store = ShellStore(initialTab: ShellTabEnum.projects);
    controller = ShellController(
      _MockWatch(),
      settings,
      store: store,
      agentsController: _MockAgents(),
      projectsController: _MockProjects(),
      workspacesController: _MockWorkspaces(),
      harnessController: _MockHarness(),
      featuresController: _MockFeatures(),
      principlesController: _MockPrinciples(),
      proposalsController: _MockProposals(),
      syncsController: _MockSyncs(),
      versionsController: _MockVersions(),
      settingsController: _MockSettings(),
      terminalController: _MockTerminal(),
    );
  });

  test(
    'given principles chosen among the others when going to projects and back to others then principles show again',
    () {
      controller
        ..selectTab(ShellTabEnum.principles)
        ..selectDestination(ShellRailDestinationEnum.projects)
        ..selectDestination(ShellRailDestinationEnum.others);

      expect(store.tab, ShellTabEnum.principles);
      expect(store.tab.destination, ShellRailDestinationEnum.others);
    },
  );

  test(
    'given nothing chosen among the others when opening others then workspaces show',
    () {
      controller.selectDestination(ShellRailDestinationEnum.others);

      expect(store.tab, ShellTabEnum.workspaces);
      expect(store.openedTabs, contains(ShellTabEnum.workspaces));
    },
  );

  test(
    'given projects open when the app starts and then one more opens then only the new one shows the agents page',
    () {
      controller.onOpenProjects(['app']);
      expect(store.tab, ShellTabEnum.projects);

      controller.onOpenProjects(['app', 'music_lib']);
      expect(store.tab, ShellTabEnum.agents);
    },
  );
}
