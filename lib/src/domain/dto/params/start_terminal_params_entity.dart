class StartTerminalParamsEntity {
  final String? workingDirectory;
  final String? initialCommand;
  final Map<String, String> environment;

  const StartTerminalParamsEntity({
    this.workingDirectory,
    this.initialCommand,
    this.environment = const {},
  });
}
