import 'dart:async';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:project_tracker/src/external/channels/claude_chat_channel.dart';
import 'package:project_tracker/src/external/datasources/claude_process_datasource.dart';

class _MockClaudeProcessDatasource extends Mock
    implements ClaudeProcessDatasource {}

void main() {
  late _MockClaudeProcessDatasource process;
  late StreamController<Map<String, dynamic>> messages;
  late List<Map<String, Object?>> written;
  late ClaudeChatChannel connection;

  setUp(() {
    process = _MockClaudeProcessDatasource();
    messages = StreamController();
    written = [];
    when(() => process.messages).thenAnswer((_) => messages.stream);
    when(() => process.exitCode).thenAnswer((_) async => 0);
    when(() => process.errorOutput).thenAnswer((_) async => '');
    when(() => process.write(any())).thenAnswer(
      (invocation) {
        written.add(
          invocation.positionalArguments.single as Map<String, Object?>,
        );

        return const Result.success();
      },
    );
    connection = ClaudeChatChannel(process)..open();
  });

  test(
    'given an opened connection when sending a message then the handshake comes first and the message is a user line',
    () {
      connection.send('hello');

      expect(written.first['type'], 'control_request');
      expect((written.first['request']! as Map)['subtype'], 'initialize');
      expect(written.last, {
        'type': 'user',
        'message': {'role': 'user', 'content': 'hello'},
        'parent_tool_use_id': null,
      });
    },
  );

  test(
    'given a stream of Claude lines when listening then they become chat events and the closing one comes last',
    () async {
      final events = connection.events.toList();

      messages
        ..add({
          'type': 'system',
          'subtype': 'init',
          'session_id': 's1',
          'model': 'claude-haiku-5-5',
        })
        ..add({
          'type': 'stream_event',
          'parent_tool_use_id': null,
          'event': {
            'type': 'content_block_delta',
            'index': 0,
            'delta': {'type': 'text_delta', 'text': 'Hi'},
          },
        })
        ..add({
          'type': 'assistant',
          'parent_tool_use_id': null,
          'message': {
            'content': [
              {
                'type': 'tool_use',
                'id': 't1',
                'name': 'Bash',
                'input': {'command': 'ls -la\necho done'},
              },
            ],
            'usage': {
              'input_tokens': 2,
              'cache_creation_input_tokens': 100,
              'cache_read_input_tokens': 900,
            },
          },
        })
        ..add({
          'type': 'assistant',
          'parent_tool_use_id': 'task-1',
          'message': {
            'content': [
              {'type': 'text', 'text': 'subagent text'},
            ],
          },
        })
        ..add({
          'type': 'user',
          'parent_tool_use_id': null,
          'message': {
            'content': [
              {
                'type': 'tool_result',
                'tool_use_id': 't1',
                'content': 'file.txt',
                'is_error': false,
              },
            ],
          },
        })
        ..add({'type': 'rate_limit_event'})
        ..add({'type': 'result', 'subtype': 'success', 'is_error': false});
      await messages.close();

      final list = await events;

      expect(list.map((event) => event.runtimeType), [
        ChatStartedEventEntity,
        ChatTextDeltaEventEntity,
        ChatBlockEventEntity,
        ChatToolResultEventEntity,
        ChatTurnFinishedEventEntity,
        ChatClosedEventEntity,
      ]);
      final toolUse =
          (list[2] as ChatBlockEventEntity).block as ChatToolUseBlockEntity;
      expect(toolUse.summary, 'ls -la');
      expect((list[4] as ChatTurnFinishedEventEntity).contextTokens, 1002);
    },
  );

  test(
    'given a permission request when always allowing then the original input goes back and the chat switches to auto mode',
    () async {
      final events = connection.events.toList();
      messages.add({
        'type': 'control_request',
        'request_id': 'r1',
        'request': {
          'subtype': 'can_use_tool',
          'tool_name': 'Write',
          'display_name': 'Write',
          'input': {'file_path': '/p/hi.txt', 'content': 'hello'},
          'description': 'hi.txt',
          'tool_use_id': 't9',
          'permission_suggestions': [
            {
              'type': 'setMode',
              'mode': 'acceptEdits',
              'destination': 'session',
            },
          ],
        },
      });
      await messages.close();
      final request =
          ((await events).first as ChatPermissionRequestEventEntity).request;

      connection.answerPermission(
        request.id,
        isAllowed: true,
        shouldRemember: true,
      );

      expect(request.toolUseId, 't9');
      expect(request.canRemember, isTrue);
      expect(written.last, {
        'type': 'control_response',
        'response': {
          'subtype': 'success',
          'request_id': 'r1',
          'response': {
            'behavior': 'allow',
            'updatedInput': {'file_path': '/p/hi.txt', 'content': 'hello'},
            'updatedPermissions': [
              {'type': 'setMode', 'mode': 'auto', 'destination': 'session'},
            ],
          },
        },
      });
    },
  );

  test(
    'given a control request this host does not know when it arrives then it is answered with an error',
    () async {
      final events = connection.events.toList();
      messages.add({
        'type': 'control_request',
        'request_id': 'r2',
        'request': {'subtype': 'hook_callback'},
      });
      await messages.close();
      await events;

      expect((written.last['response']! as Map)['subtype'], 'error');
    },
  );

  test(
    'given an open chat when turning auto mode on and off then the matching permission mode requests go out',
    () {
      connection
        ..setAutoMode(isEnabled: true)
        ..setAutoMode(isEnabled: false);

      expect(
        written.skip(1).map((line) => line['request']),
        [
          {'subtype': 'set_permission_mode', 'mode': 'auto'},
          {'subtype': 'set_permission_mode', 'mode': 'default'},
        ],
      );
    },
  );
}
