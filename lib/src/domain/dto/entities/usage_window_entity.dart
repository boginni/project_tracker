import 'package:feature_agent/feature_agent.dart';

class UsageWindowEntity {
  final DateTime start;
  final DateTime end;
  final TokenUsageEntity usage;

  const UsageWindowEntity({
    required this.start,
    required this.end,
    required this.usage,
  });
}
