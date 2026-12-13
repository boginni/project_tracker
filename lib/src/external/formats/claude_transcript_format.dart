import '../../domain/dto/entities/chat_event_entity.dart';
import 'claude_stream_format.dart';
import 'json_object_format.dart';

class ClaudeTranscriptFormat {
  const ClaudeTranscriptFormat();

  List<ChatEventEntity> toEvents(List<String> lines) {
    final events = <ChatEventEntity>[];
    int? contextTokens;

    for (final line in lines) {
      final json = const JsonObjectFormat().tryRead(line);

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
              const ClaudeStreamFormat().contextTokensOf(json) ?? contextTokens;
          events.addAll(const ClaudeStreamFormat().toEvents(json));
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

  List<ChatEventEntity> _userEvents(Map<String, dynamic> json) {
    final message = json['message'];
    final content = message is Map<String, dynamic> ? message['content'] : null;

    if (content is String) {
      return [?_promptEvent(content)];
    }

    if (content is! List) {
      return const [];
    }

    final texts = content
        .whereType<Map<String, dynamic>>()
        .where((block) => block['type'] == 'text')
        .map((block) => block['text'] as String? ?? '')
        .join('\n');

    return [?_promptEvent(texts), ...const ClaudeStreamFormat().toEvents(json)];
  }

  ChatUserMessageEventEntity? _promptEvent(String text) {
    final trimmed = text.trim();

    if (trimmed.isEmpty || trimmed.startsWith('<')) {
      return null;
    }

    return ChatUserMessageEventEntity(trimmed);
  }
}
