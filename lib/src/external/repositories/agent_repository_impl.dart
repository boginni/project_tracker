import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/agent_entity.dart';
import '../../domain/dto/entities/agents_overview_entity.dart';
import '../../domain/dto/entities/usage_record_entity.dart';
import '../../domain/repositories/agent_repository.dart';
import '../datasources/claude_datasource.dart';
import '../formats/usage_summary_format.dart';

class AgentRepositoryImpl implements AgentRepository {
  final ClaudeDatasource claudeDatasource;
  final Duration pollInterval;

  const AgentRepositoryImpl(
    this.claudeDatasource, {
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
