import '../enums/run_option_kind_enum.dart';

/// A way the user saved to run a project, like an Android Studio run configuration.
class RunOptionEntity {
  const RunOptionEntity({
    required this.name,
    required this.kind,
    this.workingDirectory = '',
    this.entryPoint = '',
    this.envFile = '',
    this.arguments = '',
    this.command = '',
    this.members = const [],
  });

  final String name;

  final RunOptionKindEnum kind;

  /// Where the command runs, from the project's folder; empty for the project's folder itself.
  final String workingDirectory;

  /// From [workingDirectory] (options saved before it existed: from the project's folder): `lib/main.dart`, `bin/server.dart`, `main.py`; empty for the default.
  final String entryPoint;

  /// From [workingDirectory], like [entryPoint]; empty for none.
  final String envFile;

  /// Added to the end of the command as written.
  final String arguments;

  /// The whole command, for a shell option only.
  final String command;

  /// The names of the options a group runs together, for a group only.
  final List<String> members;

  bool get isGroup => kind == RunOptionKindEnum.group;

  RunOptionEntity withFiles({
    required String entryPoint,
    required String envFile,
  }) {
    return RunOptionEntity(
      name: name,
      kind: kind,
      workingDirectory: workingDirectory,
      entryPoint: entryPoint,
      envFile: envFile,
      arguments: arguments,
      command: command,
      members: members,
    );
  }
}
