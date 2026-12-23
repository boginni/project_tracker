class ProjectSessionEntity {
  final String sessionId;
  final String title;
  final String name;
  final String firstPrompt;
  final DateTime? lastActivityAt;
  final bool isLive;
  final bool isAgentRun;
  final int? parentPid;
  final int? contextTokens;

  const ProjectSessionEntity({
    required this.sessionId,
    required this.title,
    this.name = '',
    this.firstPrompt = '',
    this.lastActivityAt,
    this.isLive = false,
    this.isAgentRun = false,
    this.parentPid,
    this.contextTokens,
  });

  ProjectSessionEntity withTitle(String title) {
    return ProjectSessionEntity(
      sessionId: sessionId,
      title: title,
      name: name,
      firstPrompt: firstPrompt,
      lastActivityAt: lastActivityAt,
      isLive: isLive,
      isAgentRun: isAgentRun,
      parentPid: parentPid,
      contextTokens: contextTokens,
    );
  }
}
