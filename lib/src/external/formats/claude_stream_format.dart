import '../../domain/dto/entities/chat_block_entity.dart';
import '../../domain/dto/entities/chat_event_entity.dart';
import '../../domain/dto/entities/chat_permission_request_entity.dart';

class ClaudeStreamFormat {
  const ClaudeStreamFormat();

  List<ChatEventEntity> toEvents(
    Map<String, dynamic> json, {
    int? contextTokens,
  }) {
    if (json['parent_tool_use_id'] != null) {
      return const [];
    }

    return switch (json['type']) {
      'system' when json['subtype'] == 'init' => [
        ChatStartedEventEntity(
          sessionId: json['session_id'] as String? ?? '',
          model: json['model'] as String? ?? '',
        ),
      ],
      'stream_event' => [?_textDelta(json['event'])],
      'assistant' => [
        for (final block in _contentBlocks(json)) ?_blockEvent(block),
      ],
      'user' => [
        for (final block in _contentBlocks(json))
          if (block['type'] == 'tool_result')
            ChatToolResultEventEntity(
              toolUseId: block['tool_use_id'] as String? ?? '',
              content: _textOf(block['content']),
              isError: block['is_error'] == true,
            ),
      ],
      'control_request' => [?_permissionRequest(json)],
      'result' => [
        ChatTurnFinishedEventEntity(
          isError: json['is_error'] == true,
          errorMessage: json['is_error'] == true
              ? json['result'] as String? ?? json['subtype'] as String?
              : null,
          contextTokens: contextTokens,
        ),
      ],
      _ => const [],
    };
  }

  int? contextTokensOf(Map<String, dynamic> json) {
    if (json['type'] != 'assistant' || json['parent_tool_use_id'] != null) {
      return null;
    }

    final message = json['message'];
    final usage = message is Map<String, dynamic> ? message['usage'] : null;

    if (usage is! Map<String, dynamic>) {
      return null;
    }

    int count(String field) => (usage[field] as num?)?.toInt() ?? 0;

    final total =
        count('input_tokens') +
        count('cache_creation_input_tokens') +
        count('cache_read_input_tokens');

    return total > 0 ? total : null;
  }

  String summaryOf(String toolName, Map<String, Object?> input) {
    final summaryField = switch (toolName) {
      'Bash' => 'command',
      'Read' || 'Write' || 'Edit' || 'NotebookEdit' => 'file_path',
      'Grep' || 'Glob' => 'pattern',
      'WebFetch' => 'url',
      'WebSearch' => 'query',
      'Task' || 'Agent' => 'description',
      'Skill' => 'skill',
      _ => null,
    };

    final summary =
        input[summaryField] ??
        input.values.whereType<String>().firstOrNull ??
        '';

    return '$summary'.split('\n').first;
  }

  ChatTextDeltaEventEntity? _textDelta(Object? event) {
    if (event is! Map<String, dynamic> ||
        event['type'] != 'content_block_delta') {
      return null;
    }

    final delta = event['delta'];

    if (delta is! Map<String, dynamic> || delta['type'] != 'text_delta') {
      return null;
    }

    return ChatTextDeltaEventEntity(delta['text'] as String? ?? '');
  }

  ChatBlockEventEntity? _blockEvent(Map<String, dynamic> block) {
    return switch (block['type']) {
      'text' => ChatBlockEventEntity(
        ChatTextBlockEntity(block['text'] as String? ?? ''),
      ),
      'tool_use' => ChatBlockEventEntity(_toolUse(block)),
      _ => null,
    };
  }

  ChatToolUseBlockEntity _toolUse(Map<String, dynamic> block) {
    final name = block['name'] as String? ?? '';
    final input = block['input'] is Map<String, dynamic>
        ? block['input'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return ChatToolUseBlockEntity(
      id: block['id'] as String? ?? '',
      toolName: name,
      summary: summaryOf(name, input),
      input: input,
    );
  }

  ChatPermissionRequestEventEntity? _permissionRequest(
    Map<String, dynamic> json,
  ) {
    final request = json['request'];

    if (request is! Map<String, dynamic> ||
        request['subtype'] != 'can_use_tool') {
      return null;
    }

    final toolName =
        request['display_name'] as String? ??
        request['tool_name'] as String? ??
        '';
    final input = request['input'] is Map<String, dynamic>
        ? request['input'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return ChatPermissionRequestEventEntity(
      ChatPermissionRequestEntity(
        id: json['request_id'] as String? ?? '',
        toolUseId: request['tool_use_id'] as String? ?? '',
        toolName: toolName,
        description:
            request['description'] as String? ?? summaryOf(toolName, input),
        canRemember: true,
      ),
    );
  }

  List<Map<String, dynamic>> _contentBlocks(Map<String, dynamic> json) {
    final message = json['message'];
    final content = message is Map<String, dynamic> ? message['content'] : null;

    return content is List
        ? content.whereType<Map<String, dynamic>>().toList()
        : const [];
  }

  String _textOf(Object? content) => switch (content) {
    final String text => text,
    final List<dynamic> blocks =>
      blocks
          .whereType<Map<String, dynamic>>()
          .map((block) => block['text'] as String? ?? '')
          .join('\n'),
    _ => '',
  };
}
