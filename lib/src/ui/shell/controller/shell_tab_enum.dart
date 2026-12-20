import 'shell_rail_destination_enum.dart';

enum ShellTabEnum {
  projects,
  workspaces,
  harness,
  features,
  principles,
  proposals,
  syncs,
  versions,
  agents;

  ShellRailDestinationEnum get destination => switch (this) {
    ShellTabEnum.projects => ShellRailDestinationEnum.projects,
    ShellTabEnum.agents => ShellRailDestinationEnum.agents,
    _ => ShellRailDestinationEnum.others,
  };
}
