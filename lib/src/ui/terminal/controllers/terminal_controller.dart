import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/params/start_agent_chat_params_entity.dart';
import '../../../domain/dto/params/start_agent_terminal_params_entity.dart';
import '../../../domain/dto/params/start_terminal_params_entity.dart';
import '../../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../../domain/repositories/agent_chat_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/repositories/terminal_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import '../../agent_chat/controllers/agent_chat_controller.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';

class TerminalController extends TerminalDockController<AgentChatStore> {
  final TerminalRepository repository;
  final AgentChatRepository chatRepository;
  final Settings settings;
  final ProjectRepository projectRepository;

  const TerminalController(
    this.repository,
    this.chatRepository,
    this.settings,
    this.projectRepository, {
    required super.store,
  });

  Future<void> openClaude({
    required String title,
    String? workingDirectory,
    List<String> addDirectories = const [],
    String? prompt,
    String? sessionId,
    String? resumeSessionId,
  }) async {
    await _openProcess(
      title: title,
      start: repository.startAgent(
        StartAgentTerminalParamsEntity(
          name: title,
          workingDirectory: workingDirectory,
          addDirectories: addDirectories,
          prompt: prompt,
          sessionId: sessionId,
          resumeSessionId: resumeSessionId,
          permissionMode: _savedPermissionMode,
        ),
      ),
    );
  }

  ChatPermissionModeEnum get _savedPermissionMode =>
      settings.get(ProjectTrackerSettings.chatPermissionMode);

  Future<void> openSession({
    required String title,
    String? workingDirectory,
    String? initialCommand,
    bool isFlutterRun = false,
  }) => _openProcess(
    title: title,
    runCommand: isFlutterRun ? initialCommand : null,
    start: repository.start(
      StartTerminalParamsEntity(
        workingDirectory: workingDirectory,
        initialCommand: initialCommand,
      ),
    ),
  );

  Future<void> _openProcess({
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
    bool isShown = true,
    bool isFromBroadcast = false,
    ProjectIdentityEntity? project,
  }) async {
    final permissionMode = _savedPermissionMode;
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

    final chat =
        AgentChatStore(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title,
            sessionId: resumeSessionId,
            workingDirectory: workingDirectory,
            isFromBroadcast: isFromBroadcast,
          )
          ..isAutoMode = permissionMode == ChatPermissionModeEnum.auto
          ..project = project;
    final chatController = AgentChatController(
      settings,
      store: chat,
    );

    addTab(chat, isShown: isShown);

    final historyResult = resumeSessionId == null
        ? null
        : await chatRepository.history(resumeSessionId);

    if (historyResult != null && historyResult.isSuccess) {
      chatController.replay(historyResult.success);
    }

    chatController.attach(result.success);

    if (prompt != null && prompt.isNotEmpty) {
      sendTo(chat, prompt);
    }

    if (historyResult != null && historyResult.isFailure) {
      historyResult.failure.throwError();
    }

    if (project == null && workingDirectory != null) {
      await identifyProject(chat, workingDirectory);
    }
  }

  Future<void> identifyProject(
    AgentChatStore chat,
    String workingDirectory,
  ) async {
    final result = await projectRepository.getProjectIdentities();

    if (result.isFailure) {
      result.failure.throwError();
    }

    chat.project = result.success
        .where((project) => project.contains(workingDirectory))
        .firstOrNull;
  }

  void sendTo(AgentChatStore chat, String message) {
    chat.inputController.text = message;
    AgentChatController(settings, store: chat).send();
  }

  void closeChat(String chatId) {
    if (removeTab(chatId) case final chat?) {
      AgentChatController(
        settings,
        store: chat,
      ).close();
      chat.dispose();
    }
  }
}
