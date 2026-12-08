sealed class ChatBlockEntity {
  const ChatBlockEntity();
}

class ChatTextBlockEntity extends ChatBlockEntity {
  final String text;

  const ChatTextBlockEntity(this.text);
}

class ChatToolUseBlockEntity extends ChatBlockEntity {
  final String id;
  final String toolName;
  final String summary;
  final Map<String, Object?> input;

  const ChatToolUseBlockEntity({
    required this.id,
    required this.toolName,
    required this.summary,
    required this.input,
  });
}
