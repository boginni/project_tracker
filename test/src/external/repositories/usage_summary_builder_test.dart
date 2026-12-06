import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/token_usage_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/usage_record_entity.dart';
import 'package:project_tracker/src/external/repositories/usage_summary_builder.dart';

void main() {
  UsageRecordEntity record(DateTime at, int output) => UsageRecordEntity(
    requestId: '$at',
    sessionId: 's',
    timestamp: at,
    model: 'm',
    usage: TokenUsageEntity(output: output, cacheRead: 10),
  );

  test(
    'given records across days when summarizing then the window starts at the hour after the last gap',
    () {
      final now = DateTime(2026, 12, 6, 15, 30);
      final summary = const UsageSummaryBuilder().build([
        record(DateTime(2026, 12, 5, 13, 10), 100),
        record(DateTime(2026, 12, 6, 9, 45), 1),
        record(DateTime(2026, 12, 6, 14, 50), 2),
        record(DateTime(2026, 12, 6, 15, 0), 4),
        record(DateTime(2026, 11, 20), 1000),
      ], now);

      final window = summary.currentWindow!;
      expect(window.start, DateTime(2026, 12, 6, 14));
      expect(window.end, DateTime(2026, 12, 6, 19));
      expect(window.usage.output, 6);
      expect(summary.lastHour.output, 6);
      expect(summary.today.output, 7);
      expect(summary.today.total, 37);
      expect(summary.lastSevenDays.output, 107);
    },
  );

  test('given only old records when summarizing then there is no window', () {
    final summary = const UsageSummaryBuilder().build([
      record(DateTime(2026, 12, 6, 8), 1),
    ], DateTime(2026, 12, 6, 15));

    expect(summary.currentWindow, isNull);
  });
}
