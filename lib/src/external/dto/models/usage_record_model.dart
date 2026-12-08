import 'dart:convert';

import '../../../domain/dto/entities/token_usage_entity.dart';
import '../../../domain/dto/entities/usage_record_entity.dart';

abstract final class UsageRecordModel {
  static UsageRecordEntity? fromTranscriptLine(String line) {
    if (!line.contains('"usage"') || !line.contains('"assistant"')) {
      return null;
    }

    final Object? decoded;

    try {
      decoded = jsonDecode(line);
    } on FormatException {
      return null;
    }

    if (decoded is! Map<String, dynamic> || decoded['type'] != 'assistant') {
      return null;
    }

    final message = decoded['message'];

    if (message is! Map<String, dynamic>) {
      return null;
    }

    final usage = message['usage'];
    final timestamp = DateTime.tryParse(decoded['timestamp'] as String? ?? '');
    final requestId =
        decoded['requestId'] as String? ?? message['id'] as String?;

    if (usage is! Map<String, dynamic> ||
        timestamp == null ||
        requestId == null) {
      return null;
    }

    int count(String key) => (usage[key] as num?)?.toInt() ?? 0;

    return UsageRecordEntity(
      requestId: requestId,
      sessionId: decoded['sessionId'] as String? ?? '',
      timestamp: timestamp.toLocal(),
      model: message['model'] as String? ?? '',
      usage: TokenUsageEntity(
        input: count('input_tokens'),
        cacheCreation: count('cache_creation_input_tokens'),
        cacheRead: count('cache_read_input_tokens'),
        output: count('output_tokens'),
      ),
      isSidechain: decoded['isSidechain'] == true,
    );
  }
}
