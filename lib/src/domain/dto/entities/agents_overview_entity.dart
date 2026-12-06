import 'agent_entity.dart';
import 'usage_summary_entity.dart';

class AgentsOverviewEntity {
  final List<AgentEntity> agents;
  final UsageSummaryEntity summary;

  const AgentsOverviewEntity({
    required this.agents,
    required this.summary,
  });
}
