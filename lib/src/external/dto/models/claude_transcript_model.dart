import 'dart:convert';

import '../../../domain/dto/entities/chat_event_entity.dart';
import 'claude_stream_event_model.dart';

abstract final class ClaudeTranscriptModel {
  static List<ChatEventEntity> toEvents(List<String> lines) {
    final events = <ChatEventEntity>[];
    int? contextTokens;

    for (final line in lines) {
      final json = _decode(line);

      if (json == null ||
          json['isSidechain'] == true ||
          json['isMeta'] == true ||
          json['isCompactSummary'] == true) {
        continue;
      }

      switch (json['type']) {
        case 'user':
          events.addAll(_userEvents(json));
        case 'assistant':
          contextTokens =
              ClaudeStreamEventModel.contextTokensOf(json) ?? contextTokens;
          events.addAll(ClaudeStreamEventModel.toEvents(json));
      }
    }

    return [
      ...events,
      if (events.isNotEmpty)
        ChatTurnFinishedEventEntity(
          isError: false,
          contextTokens: contextTokens,
        ),
    ];
  }

  static List<ChatEventEntity> _userEvents(Map<String, dynamic> json) {
    final message = json['message'];
    final content = message is Map<String, dynamic> ? message['content'] : null;

    if (content is String) {
      return [?_prompt(content)];
    }

    if (content is! List) {
      return const [];
    }

    final texts = content
        .whereType<Map<String, dynamic>>()
        .where((block) => block['type'] == 'text')
        .map((block) => block['text'] as String? ?? '')
        .join('\n');

    return [?_prompt(texts), ...ClaudeStreamEventModel.toEvents(json)];
  }

  static ChatUserMessageEventEntity? _prompt(String text) {
    final trimmed = text.trim();

    if (trimmed.isEmpty || trimmed.startsWith('<')) {
      return null;
    }

    return ChatUserMessageEventEntity(trimmed);
  }

  static Map<String, dynamic>? _decode(String line) {
    try {
      final json = jsonDecode(line);
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }
}
