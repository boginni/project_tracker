import 'agent_brief_entity.dart';

class PrincipleWritingBriefEntity {
  final AgentBriefEntity agent;
  final String writingRulesPath;
  final String writingRules;

  const PrincipleWritingBriefEntity({
    required this.agent,
    required this.writingRulesPath,
    required this.writingRules,
  });
}
