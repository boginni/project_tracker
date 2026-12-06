import 'token_usage_entity.dart';

class UsageRecordEntity {
  final String requestId;
  final String sessionId;
  final DateTime timestamp;
  final String model;
  final TokenUsageEntity usage;

  const UsageRecordEntity({
    required this.requestId,
    required this.sessionId,
    required this.timestamp,
    required this.model,
    required this.usage,
  });
}
