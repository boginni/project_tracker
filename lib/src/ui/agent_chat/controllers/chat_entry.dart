import '../../../domain/dto/entities/chat_block_entity.dart';
import '../../../domain/dto/entities/chat_permission_request_entity.dart';

sealed class ChatEntry {
  const ChatEntry();
}

class UserChatEntry extends ChatEntry {
  final String text;

  const UserChatEntry(this.text);
}

class AssistantChatEntry extends ChatEntry {
  final String text;
  final bool isStreaming;

  const AssistantChatEntry(this.text, {this.isStreaming = false});
}

class ToolChatEntry extends ChatEntry {
  final ChatToolUseBlockEntity toolUse;
  final String? result;
  final bool isError;
  final ChatPermissionRequestEntity? permission;

  const ToolChatEntry(
    this.toolUse, {
    this.result,
    this.isError = false,
    this.permission,
  });

  ToolChatEntry withPermission(ChatPermissionRequestEntity? permission) =>
      ToolChatEntry(
        toolUse,
        result: result,
        isError: isError,
        permission: permission,
      );
}

class TurnErrorChatEntry extends ChatEntry {
  final String message;

  const TurnErrorChatEntry(this.message);
}

class ClosedChatEntry extends ChatEntry {
  final int exitCode;
  final String errorOutput;

  const ClosedChatEntry({required this.exitCode, required this.errorOutput});
}
