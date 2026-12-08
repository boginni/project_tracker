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
}
