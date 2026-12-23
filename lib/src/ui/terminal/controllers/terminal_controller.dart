import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/params/start_terminal_params_entity.dart';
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
  final AgentChatHistoryRepository chatHistory;
  final AgentProviderEntity provider;

  const TerminalController(
    this.repository,
    this.chatRepository,
    this.settings,
    this.projectRepository,
    this.chatHistory,
    this.provider, {
    required super.store,
  });

  Future<void> moveSavedChatNames() async {
    final names = settings.get(ProjectTrackerSettings.chatNames);

    for (final sessionName in names.entries) {
      final sessionId = sessionName.key;
      final name = sessionName.value;
      final foundResult = await chatHistory.recordOf(sessionId);

      if (foundResult.isFailure) {
        foundResult.failure.throwError();
      }

      final now = DateTime.now();
      final savedResult = await chatHistory.saveRecord(
        foundResult.success?.copyWith(name: name) ??
            AgentChatRecordEntity(
              sessionId: sessionId,
              providerId: provider.id,
              model: provider.defaultModel,
              name: name,
              workingDirectory: '',
              startedAt: now,
              updatedAt: now,
            ),
      );

      if (savedResult.isFailure) {
        savedResult.failure.throwError();
      }
    }

    if (names.isNotEmpty) {
      settings.set(ProjectTrackerSettings.chatNames, const {});
    }
  }

  AgentChatController chatControllerOf(AgentChatStore chat) =>
      AgentChatController(settings, chatHistory, provider, store: chat);

  Future<void> openAgentTerminal({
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
    List<String> addDirectories = const [],
    String? resumeSessionId,
    String? prompt,
    bool isShown = true,
    bool isFromBroadcast = false,
    ProjectIdentityEntity? project,
  }) async {
    final permissionMode = _savedPermissionMode;
    final recordResult = resumeSessionId == null
        ? null
        : await chatHistory.recordOf(resumeSessionId);
    final recordName = recordResult?.isSuccess == true
        ? recordResult?.success?.name
        : null;
    final savedName = recordName != null && recordName.isNotEmpty
        ? recordName
        : null;
    final result = await chatRepository.start(
      StartAgentChatParamsEntity(
        workingDirectory: workingDirectory,
        addDirectories: addDirectories,
        resumeSessionId: resumeSessionId,
        permissionMode: permissionMode,
        model: recordResult?.isSuccess == true
            ? recordResult?.success?.model
            : null,
      ),
    );

    if (result.isFailure) {
      showFailure(result.failure);
      result.failure.throwError();
    }

    final chat =
        AgentChatStore(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: savedName ?? title,
            sessionId: resumeSessionId,
            workingDirectory: workingDirectory,
            isFromBroadcast: isFromBroadcast,
          )
          ..isAutoMode = permissionMode == ChatPermissionModeEnum.auto
          ..isRenamed = savedName != null
          ..project = project;
    final chatController = chatControllerOf(chat);

    addTab(chat, isShown: isShown);

    final historyFailure = resumeSessionId == null
        ? null
        : await _replayHistory(chatController, resumeSessionId);

    chatController.attach(result.success);

    if (prompt != null && prompt.isNotEmpty) {
      sendTo(chat, prompt);
    }

    if (recordResult != null && recordResult.isFailure) {
      recordResult.failure.throwError();
    }

    historyFailure?.throwError();

    if (project == null && workingDirectory != null) {
      await identifyProject(chat, workingDirectory);
    }
  }

  Future<Failure?> _replayHistory(
    AgentChatController chatController,
    String sessionId,
  ) async {
    final pageResult = await chatHistory.events(sessionId);

    if (pageResult.isSuccess && pageResult.success.events.isNotEmpty) {
      final page = pageResult.success;

      chatController.replay(page.events);
      chatController.store.earlierHistoryEnd = page.hasEarlier
          ? page.start
          : null;

      return null;
    }

    final agentResult = await chatRepository.history(sessionId);

    if (agentResult.isFailure) {
      return agentResult.failure;
    }

    chatController
      ..replay(agentResult.success)
      ..adoptHistory(agentResult.success);

    return pageResult.isFailure ? pageResult.failure : null;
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

  void startRenaming(AgentChatStore chat) {
    chatControllerOf(chat).startRenaming();
  }

  void cancelRenaming(AgentChatStore chat) {
    chatControllerOf(chat).cancelRenaming();
  }

  void rename(AgentChatStore chat) {
    chatControllerOf(chat).rename();
  }

  void sendTo(AgentChatStore chat, String message) {
    chat.inputController.text = message;
    chatControllerOf(chat).send();
  }

  void closeChat(String chatId) {
    if (removeTab(chatId) case final chat?) {
      chatControllerOf(chat).close();
      chat.dispose();
    }
  }
}
