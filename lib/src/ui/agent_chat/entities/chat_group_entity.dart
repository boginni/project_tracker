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
      final entry = entries[index];
      final isUser = entry is UserChatEntryEntity;

      if (groups.lastOrNull case final lastGroup?
          when !isUser && !lastGroup.isUser) {
        lastGroup.entries.add(entry);
      } else {
        groups.add(
          ChatGroupEntity(start: index, isUser: isUser, entries: [entry]),
        );
      }
    }

    return groups;
  }

  String get plainText => [
    for (final entry in entries)
      switch (entry) {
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
