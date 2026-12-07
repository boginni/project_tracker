import '../enums/claude_session_status_enum.dart';

class ClaudeSessionEntity {
  final int pid;
  final int? parentPid;
  final String sessionId;
  final String name;
  final String workingDirectory;
  final ClaudeSessionStatusEnum status;
  final DateTime? startedAt;

  const ClaudeSessionEntity({
    required this.pid,
    required this.sessionId,
    required this.name,
    required this.workingDirectory,
    required this.status,
    this.parentPid,
    this.startedAt,
  });
}
