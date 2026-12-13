class AgentBriefEntity {
  final String workingDirectory;
  final List<String> addDirectories;
  final List<String> filesLoadedAtStart;
  final List<String> filesToldToRead;
  final String prompt;
  final String? sessionId;

  const AgentBriefEntity({
    required this.workingDirectory,
    required this.prompt,
    this.addDirectories = const [],
    this.filesLoadedAtStart = const [],
    this.filesToldToRead = const [],
    this.sessionId,
  });
}
