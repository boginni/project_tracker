import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/params/start_agent_chat_params_entity.dart';
import '../../../domain/dto/params/start_agent_terminal_params_entity.dart';
import '../../../domain/dto/params/start_terminal_params_entity.dart';
import '../../../domain/repositories/agent_chat_repository.dart';
import '../../../domain/repositories/terminal_repository.dart';
import '../../agent_chat/controllers/agent_chat_controller.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import 'dock_section_enum.dart';
import 'terminal_store.dart';

class TerminalController {
  final TerminalRepository repository;
  final AgentChatRepository chatRepository;
  final TerminalStore store;

  const TerminalController(
    this.repository,
    this.chatRepository, {
    required this.store,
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
    flutterRunCommand: isFlutterRun ? initialCommand : null,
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
    String? flutterRunCommand,
  }) async {
    final result = await start;

    if (result.isFailure) {
      store.isOpen = true;
      store.failure = result.failure;
      result.failure.throwError();
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    final session = TerminalSession(
      id: id,
      title: title,
      process: result.success,
    );

    store.addSession(
      session,
      flutterRunCommand: flutterRunCommand,
    );

    session.start(onExit: (exitCode) => store.markExited(id, exitCode));
  }

  Future<void> openChat({
    required String title,
    String? workingDirectory,
    String? resumeSessionId,
  }) async {
    final result = await chatRepository.start(
      StartAgentChatParamsEntity(
        workingDirectory: workingDirectory,
        resumeSessionId: resumeSessionId,
      ),
    );

    if (result.isFailure) {
      store.isOpen = true;
      store.failure = result.failure;
      result.failure.throwError();
    }

    final chat = AgentChatStore(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      sessionId: resumeSessionId,
    );
    final chatController = AgentChatController(store: chat);

    store.addChat(chat);

    final history = resumeSessionId == null
        ? null
        : await chatRepository.history(resumeSessionId);

    if (history != null && history.isSuccess) {
      chatController.replay(history.success);
    }

    chatController.attach(result.success);

    if (history != null && history.isFailure) {
      history.failure.throwError();
    }
  }

  void closeChat(String chatId) {
    final chat = store.chats.where((chat) => chat.id == chatId).firstOrNull;

    store.removeChat(chatId);

    if (chat != null) {
      AgentChatController(store: chat).close();
      chat.dispose();
    }
  }

  Future<void> closeSession(String sessionId) async {
    final session = _session(sessionId);

    store.removeSession(sessionId);
    session?.close();
  }

  void sendKey(String sessionId, String key) {
    _session(sessionId)?.send(key);
  }

  void runAgain(String sessionId) {
    if (store.flutterRunCommandOf(sessionId) case final command?) {
      _session(sessionId)?.send('$command\r');
    }
  }

  TerminalSession? _session(String sessionId) =>
      store.sessions.where((s) => s.id == sessionId).firstOrNull;

  void selectSection(DockSectionEnum section) {
    store.section = section;
  }

  void selectSession(String sessionId) {
    store.activeSessionId = sessionId;
  }

  void showSession(String sessionId) {
    store.activeSessionId = sessionId;
    store.isOpen = true;
  }

  void togglePanel() {
    store.isOpen = !store.isOpen;
  }

  void resizePanel(double delta) {
    store.panelWidth = store.panelWidth + delta;
  }
}
