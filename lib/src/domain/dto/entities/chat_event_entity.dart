import 'chat_block_entity.dart';
import 'chat_permission_request_entity.dart';

sealed class ChatEventEntity {
  const ChatEventEntity();
}

class ChatStartedEventEntity extends ChatEventEntity {
  final String sessionId;
  final String model;

  const ChatStartedEventEntity({required this.sessionId, required this.model});
}

class ChatUserMessageEventEntity extends ChatEventEntity {
  final String text;

  const ChatUserMessageEventEntity(this.text);
}

class ChatTextDeltaEventEntity extends ChatEventEntity {
  final String text;

  const ChatTextDeltaEventEntity(this.text);
}

class ChatBlockEventEntity extends ChatEventEntity {
  final ChatBlockEntity block;

  const ChatBlockEventEntity(this.block);
}

class ChatToolResultEventEntity extends ChatEventEntity {
  final String toolUseId;
  final String content;
  final bool isError;

  const ChatToolResultEventEntity({
    required this.toolUseId,
    required this.content,
    required this.isError,
  });
}

class ChatPermissionRequestEventEntity extends ChatEventEntity {
  final ChatPermissionRequestEntity request;

  const ChatPermissionRequestEventEntity(this.request);
}

class ChatTurnFinishedEventEntity extends ChatEventEntity {
  final bool isError;
  final String? errorMessage;
  final int? contextTokens;

  const ChatTurnFinishedEventEntity({
    required this.isError,
    this.errorMessage,
    this.contextTokens,
  });
}

class ChatClosedEventEntity extends ChatEventEntity {
  final int exitCode;
  final String errorOutput;

  const ChatClosedEventEntity({
    required this.exitCode,
    required this.errorOutput,
  });
}
