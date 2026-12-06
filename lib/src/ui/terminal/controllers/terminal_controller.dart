import '../../../domain/dto/params/start_terminal_params_entity.dart';
import '../../../domain/repositories/terminal_repository.dart';
import 'terminal_session.dart';
import 'terminal_store.dart';

class TerminalController {
  final TerminalRepository repository;
  final TerminalStore store;

  const TerminalController(
    this.repository, {
    required this.store,
  });

  static const claudeCommand = 'claude -r --model claude-opus-5-5';
  static const claudeTaskCommand = 'claude --model claude-opus-5-5';

  Future<void> openClaude({
    required String title,
    String? workingDirectory,
    List<String> addDirectories = const [],
    String? prompt,
  }) {
    String quote(String value) => "'${value.replaceAll("'", r"'\''")}'";

    final command = [
      if (addDirectories.isNotEmpty)
        'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1',
      if (prompt == null) claudeCommand else claudeTaskCommand,
      '--name ${quote(title)}',
      for (final directory in addDirectories) '--add-dir ${quote(directory)}',
      if (prompt != null) quote(prompt.replaceAll(RegExp(r'\s+'), ' ').trim()),
    ].join(' ');

    return openSession(
      title: title,
      workingDirectory: workingDirectory,
      initialCommand: command,
    );
  }

  Future<void> openSession({
    required String title,
    String? workingDirectory,
    String? initialCommand,
  }) async {
    final result = await repository.start(
      StartTerminalParamsEntity(
        workingDirectory: workingDirectory,
        initialCommand: initialCommand,
      ),
    );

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

    store.addSession(session);
    session.start(onExit: (exitCode) => store.markExited(id, exitCode));
  }

  Future<void> closeSession(String sessionId) async {
    final session = store.sessions.where((s) => s.id == sessionId).firstOrNull;

    store.removeSession(sessionId);
    await session?.dispose();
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
