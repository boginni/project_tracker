import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/params/start_agent_chat_params_entity.dart';
import '../../../domain/dto/params/start_agent_terminal_params_entity.dart';
import '../../../domain/dto/params/start_terminal_params_entity.dart';
import '../../../domain/dto/entities/chat_settings_entity.dart';
import '../../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../../domain/repositories/agent_chat_repository.dart';
import '../../../domain/repositories/chat_settings_repository.dart';
import '../../../domain/repositories/terminal_repository.dart';
import '../../agent_chat/controllers/agent_chat_controller.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';

class TerminalController extends TerminalDockController<AgentChatStore> {
  final TerminalRepository repository;
  final AgentChatRepository chatRepository;
  final ChatSettingsRepository chatSettingsRepository;

  const TerminalController(
    this.repository,
    this.chatRepository,
    this.chatSettingsRepository, {
    required super.store,
  });

  Future<void> openClaude({
    required String title,
    String? workingDirectory,
    List<String> addDirectories = const [],
    String? prompt,
    String? sessionId,
    String? resumeSessionId,
  }) => _open(
    title: title,
    start: repository.startAgent(
      StartAgentTerminalParamsEntity(
        name: title,
        workingDirectory: workingDirectory,
        addDirectories: addDirectories,
        prompt: prompt,
        sessionId: sessionId,
        resumeSessionId: resumeSessionId,
      ),
    ),
  );

  Future<void> openSession({
    required String title,
    String? workingDirectory,
    String? initialCommand,
    bool isFlutterRun = false,
  }) => _open(
    title: title,
    runCommand: isFlutterRun ? initialCommand : null,
    start: repository.start(
      StartTerminalParamsEntity(
        workingDirectory: workingDirectory,
        initialCommand: initialCommand,
      ),
    ),
  );

  Future<void> _open({
    required String title,
    required Future<Result<TerminalProcess>> start,
    String? runCommand,
  }) async {
    final result = await start;

    if (result.isFailure) {
      showFailure(result.failure);
      result.failure.throwError();
    }

    addSession(title: title, process: result.success, runCommand: runCommand);
  }

  Future<void> openChat({
    required String title,
    String? workingDirectory,
    String? resumeSessionId,
    String? prompt,
  }) async {
    final settings = await chatSettingsRepository.getChatSettings();
    final permissionMode = settings.isSuccess
        ? settings.success.permissionMode
        : const ChatSettingsEntity().permissionMode;
    final result = await chatRepository.start(
      StartAgentChatParamsEntity(
        workingDirectory: workingDirectory,
        resumeSessionId: resumeSessionId,
        permissionMode: permissionMode,
      ),
    );

    if (result.isFailure) {
      showFailure(result.failure);
      result.failure.throwError();
    }

    final chat = AgentChatStore(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      sessionId: resumeSessionId,
    )..isAutoMode = permissionMode == ChatPermissionModeEnum.auto;
    final chatController = AgentChatController(
      chatSettingsRepository,
      store: chat,
    );

    addTab(chat);

    final history = resumeSessionId == null
        ? null
        : await chatRepository.history(resumeSessionId);

    if (history != null && history.isSuccess) {
      chatController.replay(history.success);
    }

    chatController.attach(result.success);

    if (prompt != null && prompt.isNotEmpty) {
      chat.inputController.text = prompt;
      chatController.send();
    }

    if (history != null && history.isFailure) {
      history.failure.throwError();
    }
  }

  void closeChat(String chatId) {
    if (removeTab(chatId) case final chat?) {
      AgentChatController(chatSettingsRepository, store: chat).close();
      chat.dispose();
    }
  }
}
