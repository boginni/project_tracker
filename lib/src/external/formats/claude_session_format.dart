import '../../domain/dto/entities/claude_session_entity.dart';
import '../../domain/dto/enums/claude_session_status_enum.dart';

class ClaudeSessionFormat {
  const ClaudeSessionFormat();

  ClaudeSessionEntity? fromJson(
    Map<String, dynamic> json, {
    required int? parentPid,
  }) {
    final pid = json['pid'];
    final sessionId = json['sessionId'];

    if (pid is! int || sessionId is! String) {
      return null;
    }

    final cwd = json['cwd'] as String? ?? '';
    final startedAt = json['startedAt'];

    return ClaudeSessionEntity(
      pid: pid,
      parentPid: parentPid,
      sessionId: sessionId,
      name: json['name'] as String? ?? sessionId,
      workingDirectory: cwd,
      status: switch (json['status']) {
        'busy' || 'working' || 'thinking' => ClaudeSessionStatusEnum.busy,
        'waiting' || 'blocked' => ClaudeSessionStatusEnum.waiting,
        'idle' => ClaudeSessionStatusEnum.idle,
        _ => ClaudeSessionStatusEnum.unknown,
      },
      startedAt: startedAt is int
          ? DateTime.fromMillisecondsSinceEpoch(startedAt)
          : null,
    );
  }
}
