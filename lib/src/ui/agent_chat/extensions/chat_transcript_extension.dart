import '../../../domain/dto/entities/chat_block_entity.dart';
import '../../../domain/dto/entities/chat_event_entity.dart';
import '../entities/chat_entry_entity.dart';

/// The transcript once something else happens in the chat.
extension ChatTranscriptExtension on List<ChatEntryEntity> {
  List<ChatEntryEntity> withEvent(ChatEventEntity event) {
    return switch (event) {
      ChatStartedEventEntity() => this,
      ChatUserMessageEventEntity(:final text) => [
        ..._stopStreaming(),
        UserChatEntryEntity(text),
      ],
      ChatTextDeltaEventEntity(:final text) => _appendText(text),
      ChatBlockEventEntity(block: ChatTextBlockEntity(:final text)) =>
        _completeText(text),
      ChatBlockEventEntity(block: final ChatToolUseBlockEntity toolUse) => [
        ..._stopStreaming(),
        ToolChatEntryEntity(toolUse),
      ],
      ChatToolResultEventEntity() => _withToolResult(event),
      ChatPermissionRequestEventEntity(:final request) =>
        _hasTool(request.toolUseId)
            ? _updateTool(
                request.toolUseId,
                (entry) => entry.withPermission(request),
              )
            : [
                ...this,
                ToolChatEntryEntity(
                  ChatToolUseBlockEntity(
                    id: request.toolUseId,
                    toolName: request.toolName,
                    summary: request.description,
                    input: const {},
                  ),
                  permission: request,
                ),
              ],
      ChatTurnFinishedEventEntity(:final isError, :final errorMessage) => [
        ..._stopStreaming(),
        if (isError) TurnErrorChatEntryEntity(errorMessage ?? ''),
      ],
      ChatClosedEventEntity(:final exitCode, :final errorOutput) => [
        ..._stopStreaming(),
        ClosedChatEntryEntity(
          exitCode: exitCode,
          errorOutput: errorOutput.trim(),
        ),
      ],
    };
  }

  List<ChatEntryEntity> withAnswered(String requestId) => [
    for (final entry in this)
      if (entry is ToolChatEntryEntity && entry.permission?.id == requestId)
        entry.withPermission(null)
      else
        entry,
  ];

  List<ChatEntryEntity> _appendText(String text) {
    final lastEntry = lastOrNull;

    if (lastEntry is AssistantChatEntryEntity && lastEntry.isStreaming) {
      return [
        ...take(length - 1),
        AssistantChatEntryEntity(lastEntry.text + text, isStreaming: true),
      ];
    }

    return [...this, AssistantChatEntryEntity(text, isStreaming: true)];
  }

  List<ChatEntryEntity> _completeText(String text) {
    final lastEntry = lastOrNull;
    final keptEntries =
        lastEntry is AssistantChatEntryEntity && lastEntry.isStreaming
        ? take(length - 1)
        : this;

    return [...keptEntries, AssistantChatEntryEntity(text)];
  }

  List<ChatEntryEntity> _stopStreaming() {
    final lastEntry = lastOrNull;

    if (lastEntry is AssistantChatEntryEntity && lastEntry.isStreaming) {
      return [
        ...take(length - 1),
        AssistantChatEntryEntity(lastEntry.text),
      ];
    }

    return this;
  }

  bool _hasTool(String toolUseId) => any(
    (entry) => entry is ToolChatEntryEntity && entry.toolUse.id == toolUseId,
  );

  List<ChatEntryEntity> _withToolResult(
    ChatToolResultEventEntity event,
  ) => _updateTool(
    event.toolUseId,
    (entry) => ToolChatEntryEntity(
      entry.toolUse,
      result: event.content,
      isError: event.isError,
    ),
  );

  List<ChatEntryEntity> _updateTool(
    String toolUseId,
    ToolChatEntryEntity Function(ToolChatEntryEntity entry) update,
  ) => [
    for (final entry in this)
      if (entry is ToolChatEntryEntity && entry.toolUse.id == toolUseId)
        update(entry)
      else
        entry,
  ];
}
