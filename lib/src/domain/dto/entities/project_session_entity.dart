class ProjectSessionEntity {
  final String sessionId;
  final String title;
  final String name;
  final String firstPrompt;
  final DateTime? lastActivityAt;
  final bool isLive;
  final int? parentPid;
  final int? contextTokens;

  const ProjectSessionEntity({
    required this.sessionId,
    required this.title,
    this.name = '',
    this.firstPrompt = '',
    this.lastActivityAt,
    this.isLive = false,
    this.parentPid,
    this.contextTokens,
  });
}
