import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../domain/dto/entities/agent_entity.dart';
import '../../domain/dto/entities/agents_overview_entity.dart';
import '../../domain/repositories/agent_repository.dart';
import '../formats/usage_summary_format.dart';

class AgentRepositoryImpl implements AgentRepository {
  final AgentAdapter agent;
  final Duration pollInterval;

  const AgentRepositoryImpl(
    this.agent, {
    this.pollInterval = const Duration(seconds: 4),
  });

  @override
  Stream<Result<AgentsOverviewEntity>> watchOverview() async* {
    while (true) {
      yield await getOverview();
      await Future<void>.delayed(pollInterval);
    }
  }

  @override
  Future<Result<AgentsOverviewEntity>> getOverview() async {
    try {
      final now = DateTime.now();
      final usageResult = await agent.usage?.records(
        since: now.subtract(const Duration(days: 7)),
      );
      final liveResult = await agent.sessions?.liveSessions();

      if (usageResult != null && usageResult.isFailure) {
        usageResult.failure.throwError();
      }

      if (liveResult != null && liveResult.isFailure) {
        liveResult.failure.throwError();
      }

      final records = usageResult?.success ?? const <UsageRecordEntity>[];
      final sessions = liveResult?.success ?? const <LiveAgentSessionEntity>[];
      final bySession = <String, List<UsageRecordEntity>>{};

      for (final record in records) {
        (bySession[record.sessionId] ??= []).add(record);
      }

      final agents = [
        for (final session in sessions)
          AgentEntity.fromUsage(
            session,
            bySession[session.sessionId] ?? const [],
          ),
      ]..sort((agent, otherAgent) => agent.compareByActivity(otherAgent));

      return Result.success(
        AgentsOverviewEntity(
          agents: agents,
          summary: const UsageSummaryFormat().summarize(records, now),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
