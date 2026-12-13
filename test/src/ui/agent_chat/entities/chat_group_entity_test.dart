import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_group_entity.dart';

void main() {
  test(
    'given prompts and replies with tool calls when grouping then each prompt and each reply is one bubble',
    () {
      final groups = ChatGroupEntity.groupsOf(const [
        UserChatEntryEntity('Run the tests'),
        AssistantChatEntryEntity('Running them.'),
        ToolChatEntryEntity(
          ChatToolUseBlockEntity(
            id: 't1',
            toolName: 'Bash',
            summary: 'flutter test',
            input: {},
          ),
        ),
        AssistantChatEntryEntity('All pass.'),
        UserChatEntryEntity('Thanks'),
      ]);

      expect(groups.map((group) => (group.start, group.isUser)), [
        (0, true),
        (1, false),
        (4, true),
      ]);
      expect(groups[1].toolCount, 1);
      expect(
        groups[1].plainText,
        'Running them.\n\nBash: flutter test\n\nAll pass.',
      );
    },
  );
}
