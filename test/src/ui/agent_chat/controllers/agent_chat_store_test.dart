import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_permission_request_entity.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_activity_enum.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';

void main() {
  test(
    'given a busy chat with a question pending when reading its activity then it waits for an answer',
    () {
      final store = AgentChatStore(id: '1', title: 'Chat')
        ..isBusy = true
        ..entries = [
          const ToolChatEntryEntity(
            ChatToolUseBlockEntity(
              id: 't',
              toolName: 'Bash',
              summary: 'flutter test',
              input: {},
            ),
            permission: ChatPermissionRequestEntity(
              id: 'r',
              toolUseId: 't',
              toolName: 'Bash',
              description: '',
              canRemember: false,
            ),
          ),
        ];

      expect(store.activity, ChatActivityEnum.waitingForAnswer);
      expect(store.latestLine, 'Bash flutter test');
    },
  );

  test(
    'given an agent reply over several lines when reading the latest line then it is the last one',
    () {
      final store = AgentChatStore(id: '1', title: 'Chat')
        ..entries = const [
          UserChatEntryEntity('Check it'),
          AssistantChatEntryEntity('Looking.\n\nIt compiles.\n'),
        ];

      expect(store.activity, ChatActivityEnum.idle);
      expect(store.latestLine, 'It compiles.');
    },
  );
}
