import '../enums/claude_session_status_enum.dart';
import 'claude_session_entity.dart';
import 'token_usage_entity.dart';
import 'usage_record_entity.dart';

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

  /// [records] are the session's own.
  factory AgentEntity.fromUsage(
    ClaudeSessionEntity session,
    List<UsageRecordEntity> records,
  ) {
    final latest = _latestOf(records);
    final context = _latestOf([
      for (final record in records)
        if (record.isSidechain == false) record,
    ])?.usage;

    return AgentEntity(
      session: session,
      usage: records.fold(
        TokenUsageEntity.zero,
        (sum, record) => sum + record.usage,
      ),
      model: latest?.model,
      lastActivityAt: latest?.timestamp,
      contextTokens: context == null
          ? null
          : context.input + context.cacheCreation + context.cacheRead,
    );
  }

  static UsageRecordEntity? _latestOf(List<UsageRecordEntity> records) =>
      records.isEmpty
      ? null
      : records.reduce(
          (latest, record) =>
              latest.timestamp.isAfter(record.timestamp) ? latest : record,
        );

  /// The busy ones first, then the ones heard from last.
  int compareByActivity(AgentEntity otherAgent) {
    final byIdle = (isIdle ? 1 : 0).compareTo(otherAgent.isIdle ? 1 : 0);
    final heardAt = lastActivityAt ?? session.startedAt;
    final otherHeardAt =
        otherAgent.lastActivityAt ?? otherAgent.session.startedAt;

    if (byIdle != 0) {
      return byIdle;
    }

    if (heardAt == null || otherHeardAt == null) {
      return (heardAt == null ? 1 : 0).compareTo(otherHeardAt == null ? 1 : 0);
    }

    return otherHeardAt.compareTo(heardAt);
  }

  bool get isIdle => switch (session.status) {
    ClaudeSessionStatusEnum.busy || ClaudeSessionStatusEnum.waiting => false,
    ClaudeSessionStatusEnum.idle || ClaudeSessionStatusEnum.unknown => true,
  };
}
