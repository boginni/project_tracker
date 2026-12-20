import '../../domain/dto/entities/token_usage_entity.dart';
import '../../domain/dto/entities/usage_record_entity.dart';
import '../../domain/dto/entities/usage_summary_entity.dart';
import '../../domain/dto/entities/usage_window_entity.dart';

const _windowLength = Duration(hours: 5);

class UsageSummaryFormat {
  const UsageSummaryFormat();

  /// How long one of Claude's usage limits lasts.
  UsageSummaryEntity summarize(List<UsageRecordEntity> records, DateTime now) {
    final sorted = [...records]
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final today = DateTime(now.year, now.month, now.day);

    TokenUsageEntity sumSince(DateTime since) => sorted
        .where((record) => !record.timestamp.isBefore(since))
        .fold(TokenUsageEntity.zero, (sum, record) => sum + record.usage);

    return UsageSummaryEntity(
      currentWindow: _currentWindow(sorted, now),
      lastHour: sumSince(now.subtract(const Duration(hours: 1))),
      today: sumSince(today),
      lastSevenDays: sumSince(now.subtract(const Duration(days: 7))),
    );
  }

  UsageWindowEntity? _currentWindow(
    List<UsageRecordEntity> sorted,
    DateTime now,
  ) {
    DateTime? start;
    var usage = TokenUsageEntity.zero;

    for (final record in sorted) {
      final time = record.timestamp;

      if (start == null || time.isBefore(start.add(_windowLength)) == false) {
        start = DateTime(time.year, time.month, time.day, time.hour);
        usage = TokenUsageEntity.zero;
      }

      usage = usage + record.usage;
    }

    if (start == null || now.isBefore(start.add(_windowLength)) == false) {
      return null;
    }

    return UsageWindowEntity(
      start: start,
      end: start.add(_windowLength),
      usage: usage,
    );
  }
}
