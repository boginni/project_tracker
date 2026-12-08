class StartAgentTerminalParamsEntity {
  final String name;
  final String? workingDirectory;
  final List<String> addDirectories;
  final String? prompt;
  final String? sessionId;
  final String? resumeSessionId;

  const StartAgentTerminalParamsEntity({
    required this.name,
    this.workingDirectory,
    this.addDirectories = const [],
    this.prompt,
    this.sessionId,
    this.resumeSessionId,
  });
}
