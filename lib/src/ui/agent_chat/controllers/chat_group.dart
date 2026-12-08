import 'chat_entry.dart';

class ChatGroup {
  final int start;
  final bool isUser;
  final List<ChatEntry> entries;

  const ChatGroup({
    required this.start,
    required this.isUser,
    required this.entries,
  });

  String get plainText => [
    for (final entry in entries)
      switch (entry) {
        UserChatEntry(:final text) => text,
        AssistantChatEntry(:final text) => text,
        ToolChatEntry(:final toolUse) =>
          '${toolUse.toolName}: ${toolUse.summary}',
        TurnErrorChatEntry(:final message) => message,
        ClosedChatEntry(:final errorOutput) => errorOutput,
      },
  ].where((text) => text.isNotEmpty).join('\n\n');

  int get toolCount => entries.whereType<ToolChatEntry>().length;
}

class ChatGroupBuilder {
  const ChatGroupBuilder();

  List<ChatGroup> build(List<ChatEntry> entries) {
    final groups = <ChatGroup>[];

    for (var i = 0; i < entries.length; i++) {
      final isUser = entries[i] is UserChatEntry;
      final last = groups.lastOrNull;

      if (last != null && !isUser && !last.isUser) {
        last.entries.add(entries[i]);
      } else {
        groups.add(ChatGroup(start: i, isUser: isUser, entries: [entries[i]]));
      }
    }

    return groups;
  }
}
