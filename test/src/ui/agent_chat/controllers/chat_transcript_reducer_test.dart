import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_permission_request_entity.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/chat_entry.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/chat_transcript_reducer.dart';

void main() {
  const reducer = ChatTranscriptReducer();

  List<ChatEntry> run(List<ChatEventEntity> events) =>
      events.fold(const [], reducer.apply);

  test(
    'given text deltas and then the full block when reducing then one finished assistant entry remains',
    () {
      final entries = run(const [
        ChatTextDeltaEventEntity('Hel'),
        ChatTextDeltaEventEntity('lo'),
        ChatBlockEventEntity(ChatTextBlockEntity('Hello!')),
      ]);

      expect(entries, hasLength(1));
      final entry = entries.single as AssistantChatEntry;
      expect(entry.text, 'Hello!');
      expect(entry.isStreaming, isFalse);
    },
  );

  test(
    'given a tool call that needs permission when it is answered and finishes then the card loses the question and gets the result',
    () {
      const request = ChatPermissionRequestEntity(
        id: 'r1',
        toolUseId: 't1',
        toolName: 'Bash',
        description: 'List files',
        canRemember: false,
      );
      var entries = run(const [
        ChatBlockEventEntity(
          ChatToolUseBlockEntity(
            id: 't1',
            toolName: 'Bash',
            summary: 'ls',
            input: {'command': 'ls'},
          ),
        ),
        ChatPermissionRequestEventEntity(request),
      ]);

      expect((entries.single as ToolChatEntry).permission, request);

      entries = reducer.answered(entries, 'r1');
      entries = reducer.apply(
        entries,
        const ChatToolResultEventEntity(
          toolUseId: 't1',
          content: 'a.txt',
          isError: false,
        ),
      );

      final tool = entries.single as ToolChatEntry;
      expect(tool.permission, isNull);
      expect(tool.result, 'a.txt');
    },
  );

  test(
    'given a failed turn while text was streaming when reducing then the text stops streaming and an error follows',
    () {
      final entries = run(const [
        ChatTextDeltaEventEntity('Partial'),
        ChatTurnFinishedEventEntity(isError: true, errorMessage: 'overloaded'),
      ]);

      expect((entries.first as AssistantChatEntry).isStreaming, isFalse);
      expect((entries.last as TurnErrorChatEntry).message, 'overloaded');
    },
  );
}
