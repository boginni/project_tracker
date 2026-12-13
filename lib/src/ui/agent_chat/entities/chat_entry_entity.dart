import '../../../domain/dto/entities/chat_block_entity.dart';
import '../../../domain/dto/entities/chat_permission_request_entity.dart';

sealed class ChatEntryEntity {
  const ChatEntryEntity();
}

class UserChatEntryEntity extends ChatEntryEntity {
  final String text;

  const UserChatEntryEntity(this.text);
}

class AssistantChatEntryEntity extends ChatEntryEntity {
  final String text;
  final bool isStreaming;

  const AssistantChatEntryEntity(this.text, {this.isStreaming = false});
}

class ToolChatEntryEntity extends ChatEntryEntity {
  final ChatToolUseBlockEntity toolUse;
  final String? result;
  final bool isError;
  final ChatPermissionRequestEntity? permission;

  const ToolChatEntryEntity(
    this.toolUse, {
    this.result,
    this.isError = false,
    this.permission,
  });

  ToolChatEntryEntity withPermission(ChatPermissionRequestEntity? permission) =>
      ToolChatEntryEntity(
        toolUse,
        result: result,
        isError: isError,
        permission: permission,
      );
}

class TurnErrorChatEntryEntity extends ChatEntryEntity {
  final String message;

  const TurnErrorChatEntryEntity(this.message);
}

class ClosedChatEntryEntity extends ChatEntryEntity {
  final int exitCode;
  final String errorOutput;

  const ClosedChatEntryEntity({
    required this.exitCode,
    required this.errorOutput,
  });
}
