class RunOptionEntryPointEntity {
  const RunOptionEntryPointEntity({
    required this.entryPoint,
    required this.workingDirectory,
  });

  /// Both from the project's folder.
  final String entryPoint;
  final String workingDirectory;
}
