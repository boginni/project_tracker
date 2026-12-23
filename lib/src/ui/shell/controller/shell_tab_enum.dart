import 'shell_rail_destination_enum.dart';

enum ShellTabEnum {
  projects,
  wakatime,
  agents;

  ShellRailDestinationEnum get destination => switch (this) {
    ShellTabEnum.projects => ShellRailDestinationEnum.projects,
    ShellTabEnum.agents => ShellRailDestinationEnum.agents,
    _ => ShellRailDestinationEnum.others,
  };
}
