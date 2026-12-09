import '../enums/chat_permission_mode_enum.dart';

class StartAgentChatParamsEntity {
  final String? workingDirectory;
  final String? resumeSessionId;
  final ChatPermissionModeEnum permissionMode;

  const StartAgentChatParamsEntity({
    this.workingDirectory,
    this.resumeSessionId,
    this.permissionMode = ChatPermissionModeEnum.ask,
  });
}
