import '../enums/claude_session_status_enum.dart';
import 'claude_session_entity.dart';
import 'token_usage_entity.dart';

class AgentEntity {
  final ClaudeSessionEntity session;
  final TokenUsageEntity usage;
  final String? model;
  final DateTime? lastActivityAt;
  final int? contextTokens;

  const AgentEntity({
    required this.session,
    required this.usage,
    this.model,
    this.lastActivityAt,
    this.contextTokens,
  });

  bool get isIdle => switch (session.status) {
    ClaudeSessionStatusEnum.busy || ClaudeSessionStatusEnum.waiting => false,
    ClaudeSessionStatusEnum.idle || ClaudeSessionStatusEnum.unknown => true,
  };
}
