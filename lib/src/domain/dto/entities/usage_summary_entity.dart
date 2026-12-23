import 'package:feature_agent/feature_agent.dart';
import 'usage_window_entity.dart';

class UsageSummaryEntity {
  final UsageWindowEntity? currentWindow;
  final TokenUsageEntity lastHour;
  final TokenUsageEntity today;
  final TokenUsageEntity lastSevenDays;

  const UsageSummaryEntity({
    required this.lastHour,
    required this.today,
    required this.lastSevenDays,
    this.currentWindow,
  });
}
