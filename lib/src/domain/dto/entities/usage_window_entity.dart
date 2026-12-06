import 'token_usage_entity.dart';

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
