import 'chat_entry_entity.dart';

class ChatGroupEntity {
  final int start;
  final bool isUser;
  final List<ChatEntryEntity> entries;

  const ChatGroupEntity({
    required this.start,
    required this.isUser,
    required this.entries,
  });

  /// A message of the user starts a group, and everything the agent does until
  /// the next one is another.
  static List<ChatGroupEntity> groupsOf(List<ChatEntryEntity> entries) {
    final groups = <ChatGroupEntity>[];

    for (var index = 0; index < entries.length; index++) {
      final chatEntry = entries[index];
      final isUser = chatEntry is UserChatEntryEntity;

      if (groups.lastOrNull case final lastGroup?
          when !isUser && !lastGroup.isUser) {
        lastGroup.entries.add(chatEntry);
      } else {
        groups.add(
          ChatGroupEntity(start: index, isUser: isUser, entries: [chatEntry]),
        );
      }
    }

    return groups;
  }

  String get plainText => [
    for (final chatEntry in entries)
      switch (chatEntry) {
        UserChatEntryEntity(:final text) => text,
        AssistantChatEntryEntity(:final text) => text,
        ToolChatEntryEntity(:final toolUse) =>
          '${toolUse.toolName}: ${toolUse.summary}',
        TurnErrorChatEntryEntity(:final message) => message,
        ClosedChatEntryEntity(:final errorOutput) => errorOutput,
      },
  ].where((text) => text.isNotEmpty).join('\n\n');

  int get toolCount => entries.whereType<ToolChatEntryEntity>().length;
}
