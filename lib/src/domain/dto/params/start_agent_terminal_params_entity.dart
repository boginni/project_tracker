import '../enums/chat_permission_mode_enum.dart';

class StartAgentTerminalParamsEntity {
  final String name;
  final String? workingDirectory;
  final List<String> addDirectories;
  final String? prompt;
  final String? sessionId;
  final String? resumeSessionId;
  final ChatPermissionModeEnum permissionMode;

  const StartAgentTerminalParamsEntity({
    required this.name,
    this.workingDirectory,
    this.addDirectories = const [],
    this.prompt,
    this.sessionId,
    this.resumeSessionId,
    this.permissionMode = ChatPermissionModeEnum.ask,
  });

  bool get isAgentRun => prompt != null;

  StartAgentTerminalParamsEntity withSessionId(String sessionId) =>
      StartAgentTerminalParamsEntity(
        name: name,
        workingDirectory: workingDirectory,
        addDirectories: addDirectories,
        prompt: prompt,
        sessionId: sessionId,
        resumeSessionId: resumeSessionId,
        permissionMode: permissionMode,
      );
}
