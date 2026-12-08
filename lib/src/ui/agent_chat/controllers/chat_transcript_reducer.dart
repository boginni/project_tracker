import '../../../domain/dto/entities/chat_block_entity.dart';
import '../../../domain/dto/entities/chat_event_entity.dart';
import 'chat_entry.dart';

class ChatTranscriptReducer {
  const ChatTranscriptReducer();

  List<ChatEntry> apply(List<ChatEntry> entries, ChatEventEntity event) {
    return switch (event) {
      ChatStartedEventEntity() => entries,
      ChatUserMessageEventEntity(:final text) => [
        ..._stopStreaming(entries),
        UserChatEntry(text),
      ],
      ChatTextDeltaEventEntity(:final text) => _appendText(entries, text),
      ChatBlockEventEntity(block: ChatTextBlockEntity(:final text)) =>
        _completeText(entries, text),
      ChatBlockEventEntity(block: final ChatToolUseBlockEntity toolUse) => [
        ..._stopStreaming(entries),
        ToolChatEntry(toolUse),
      ],
      ChatToolResultEventEntity() => _withToolResult(entries, event),
      ChatPermissionRequestEventEntity(:final request) =>
        _hasTool(entries, request.toolUseId)
            ? _updateTool(
                entries,
                request.toolUseId,
                (entry) => entry.withPermission(request),
              )
            : [
                ...entries,
                ToolChatEntry(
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
        ..._stopStreaming(entries),
        if (isError) TurnErrorChatEntry(errorMessage ?? ''),
      ],
      ChatClosedEventEntity(:final exitCode, :final errorOutput) => [
        ..._stopStreaming(entries),
        ClosedChatEntry(exitCode: exitCode, errorOutput: errorOutput.trim()),
      ],
    };
  }

  List<ChatEntry> answered(List<ChatEntry> entries, String requestId) => [
    for (final entry in entries)
      if (entry is ToolChatEntry && entry.permission?.id == requestId)
        entry.withPermission(null)
      else
        entry,
  ];

  List<ChatEntry> _appendText(List<ChatEntry> entries, String text) {
    final last = entries.lastOrNull;

    if (last is AssistantChatEntry && last.isStreaming) {
      return [
        ...entries.take(entries.length - 1),
        AssistantChatEntry(last.text + text, isStreaming: true),
      ];
    }

    return [...entries, AssistantChatEntry(text, isStreaming: true)];
  }

  List<ChatEntry> _completeText(List<ChatEntry> entries, String text) {
    final last = entries.lastOrNull;
    final kept = last is AssistantChatEntry && last.isStreaming
        ? entries.take(entries.length - 1)
        : entries;

    return [...kept, AssistantChatEntry(text)];
  }

  List<ChatEntry> _stopStreaming(List<ChatEntry> entries) {
    final last = entries.lastOrNull;

    if (last is AssistantChatEntry && last.isStreaming) {
      return [
        ...entries.take(entries.length - 1),
        AssistantChatEntry(last.text),
      ];
    }

    return entries;
  }

  bool _hasTool(List<ChatEntry> entries, String toolUseId) => entries.any(
    (entry) => entry is ToolChatEntry && entry.toolUse.id == toolUseId,
  );

  List<ChatEntry> _withToolResult(
    List<ChatEntry> entries,
    ChatToolResultEventEntity event,
  ) => _updateTool(
    entries,
    event.toolUseId,
    (entry) => ToolChatEntry(
      entry.toolUse,
      result: event.content,
      isError: event.isError,
    ),
  );

  List<ChatEntry> _updateTool(
    List<ChatEntry> entries,
    String toolUseId,
    ToolChatEntry Function(ToolChatEntry entry) update,
  ) => [
    for (final entry in entries)
      if (entry is ToolChatEntry && entry.toolUse.id == toolUseId)
        update(entry)
      else
        entry,
  ];
}
