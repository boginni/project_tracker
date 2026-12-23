import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_controller.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_controller.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_controller.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_rail_destination_enum.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_store.dart';
import 'package:project_tracker/src/ui/shell/controller/shell_tab_enum.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/wakatime/controllers/wakatime_controller.dart';

class _MockWatch extends Mock implements TrackerWatchRepository {}

class _MockAgents extends Mock implements AgentsController {}

class _MockProjects extends Mock implements ProjectsController {}

class _MockWakaTime extends Mock implements WakaTimeController {}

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
      wakaTimeController: _MockWakaTime(),
      settingsController: _MockSettings(),
      terminalController: _MockTerminal(),
    );
  });

  test(
    'given WakaTime chosen among the others when going to projects and back to others then WakaTime shows again',
    () {
      controller
        ..selectTab(ShellTabEnum.wakatime)
        ..selectDestination(ShellRailDestinationEnum.projects)
        ..selectDestination(ShellRailDestinationEnum.others);

      expect(store.tab, ShellTabEnum.wakatime);
      expect(store.tab.destination, ShellRailDestinationEnum.others);
    },
  );

  test(
    'given nothing chosen among the others when opening others then WakaTime shows',
    () {
      controller.selectDestination(ShellRailDestinationEnum.others);

      expect(store.tab, ShellTabEnum.wakatime);
      expect(store.openedTabs, contains(ShellTabEnum.wakatime));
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
