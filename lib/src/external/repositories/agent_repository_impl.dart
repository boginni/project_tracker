import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/agent_entity.dart';
import '../../domain/dto/entities/agents_overview_entity.dart';
import '../../domain/dto/entities/claude_session_entity.dart';
import '../../domain/dto/entities/token_usage_entity.dart';
import '../../domain/dto/entities/usage_record_entity.dart';
import '../../domain/dto/enums/claude_session_status_enum.dart';
import '../../domain/repositories/agent_repository.dart';
import '../datasources/claude_datasource.dart';
import 'usage_summary_builder.dart';

class AgentRepositoryImpl implements AgentRepository {
  final ClaudeDatasource claudeDatasource;

  const AgentRepositoryImpl(this.claudeDatasource);

  static const pollInterval = Duration(seconds: 4);

  @override
  Stream<Result<AgentsOverviewEntity>> watchOverview() async* {
    while (true) {
      yield await _overview();
      await Future<void>.delayed(pollInterval);
    }
  }

  Future<Result<AgentsOverviewEntity>> _overview() async {
    try {
      final now = DateTime.now();
      final records = await claudeDatasource.usageRecords(
        since: now.subtract(const Duration(days: 7)),
      );
      final sessions = await claudeDatasource.liveSessions();
      final bySession = <String, List<UsageRecordEntity>>{};

      for (final record in records) {
        (bySession[record.sessionId] ??= []).add(record);
      }

      final agents = [
        for (final session in sessions)
          _agent(session, bySession[session.sessionId] ?? const []),
      ]..sort(_byActivity);

      return Result.success(
        AgentsOverviewEntity(
          agents: agents,
          summary: const UsageSummaryBuilder().build(records, now),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  AgentEntity _agent(
    ClaudeSessionEntity session,
    List<UsageRecordEntity> records,
  ) {
    final last = _latest(records);
    final lastMain = _latest([
      for (final record in records)
        if (!record.isSidechain) record,
    ]);
    final context = lastMain?.usage;

    return AgentEntity(
      session: session,
      usage: records.fold(
        TokenUsageEntity.zero,
        (sum, record) => sum + record.usage,
      ),
      model: last?.model,
      lastActivityAt: last?.timestamp,
      contextTokens: context == null
          ? null
          : context.input + context.cacheCreation + context.cacheRead,
    );
  }

  UsageRecordEntity? _latest(List<UsageRecordEntity> records) => records.isEmpty
      ? null
      : records.reduce((a, b) => a.timestamp.isAfter(b.timestamp) ? a : b);

  int _byActivity(AgentEntity a, AgentEntity b) {
    int rank(ClaudeSessionStatusEnum status) => switch (status) {
      ClaudeSessionStatusEnum.busy => 0,
      ClaudeSessionStatusEnum.waiting => 1,
      ClaudeSessionStatusEnum.idle => 2,
      ClaudeSessionStatusEnum.unknown => 3,
    };

    final byStatus = rank(a.session.status).compareTo(rank(b.session.status));

    return byStatus != 0 ? byStatus : b.usage.total.compareTo(a.usage.total);
  }
}
