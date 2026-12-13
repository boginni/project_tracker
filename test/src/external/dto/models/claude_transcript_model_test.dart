import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:project_tracker/src/external/formats/claude_transcript_format.dart';

void main() {
  test(
    'given a saved session when reading it then prompts, replies and tool calls come back as chat events without meta or subagent lines',
    () {
      final lines = [
        {
          'type': 'user',
          'message': {'role': 'user', 'content': 'Run the tests'},
        },
        {
          'type': 'user',
          'isMeta': true,
          'message': {'role': 'user', 'content': 'Caveat: hidden'},
        },
        {
          'type': 'user',
          'message': {
            'role': 'user',
            'content': '<command-name>/clear</command-name>',
          },
        },
        {
          'type': 'assistant',
          'message': {
            'content': [
              {
                'type': 'tool_use',
                'id': 't1',
                'name': 'Bash',
                'input': {'command': 'flutter test'},
              },
            ],
            'usage': {'input_tokens': 10, 'cache_read_input_tokens': 90},
          },
        },
        {
          'type': 'assistant',
          'isSidechain': true,
          'message': {
            'content': [
              {'type': 'text', 'text': 'subagent'},
            ],
          },
        },
        {
          'type': 'user',
          'message': {
            'content': [
              {'type': 'tool_result', 'tool_use_id': 't1', 'content': 'ok'},
            ],
          },
        },
        {
          'type': 'assistant',
          'message': {
            'content': [
              {'type': 'text', 'text': 'All pass.'},
            ],
          },
        },
      ].map(jsonEncode).toList()..add('not json');

      final events = const ClaudeTranscriptFormat().toEvents(lines);

      expect(events, hasLength(5));
      expect((events[0] as ChatUserMessageEventEntity).text, 'Run the tests');
      expect(
        ((events[1] as ChatBlockEventEntity).block as ChatToolUseBlockEntity)
            .summary,
        'flutter test',
      );
      expect((events[2] as ChatToolResultEventEntity).content, 'ok');
      expect(
        ((events[3] as ChatBlockEventEntity).block as ChatTextBlockEntity).text,
        'All pass.',
      );
      expect((events[4] as ChatTurnFinishedEventEntity).contextTokens, 100);
    },
  );
}
