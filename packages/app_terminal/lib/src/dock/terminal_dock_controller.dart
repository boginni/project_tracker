import '../process/terminal_process.dart';
import '../session/terminal_session.dart';
import 'dock_section_enum.dart';
import 'dock_tab.dart';
import 'terminal_dock_store.dart';

class TerminalDockController<T extends DockTab> {
  final TerminalDockStore<T> store;

  const TerminalDockController({required this.store});

  TerminalSession addSession({
    required String title,
    required TerminalProcess process,
    String? runCommand,
  }) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final session = TerminalSession(id: id, title: title, process: process);

    store.addSession(session, runCommand: runCommand);
    session.start(onExit: (exitCode) => store.markExited(id, exitCode));

    return session;
  }

  void showFailure(Object failure) {
    store.isOpen = true;
    store.failure = failure;
  }

  void addTab(T tab, {bool isShown = true}) {
    store.addTab(tab, isShown: isShown);
  }

  void showAgents() {
    store.showAgents();
  }

  T? removeTab(String tabId) {
    final tab = store.tabs.where((tab) => tab.id == tabId).firstOrNull;

    store.removeTab(tabId);

    return tab;
  }

  Future<void> closeSession(String sessionId) async {
    final session = _sessionOf(sessionId);

    store.removeSession(sessionId);
    session?.close();
  }

  void sendKey(String sessionId, String keySequence) {
    _sessionOf(sessionId)?.send(keySequence);
  }

  void runAgain(String sessionId) {
    if (store.runCommandOf(sessionId) case final command?) {
      _sessionOf(sessionId)?.send('$command\r');
    }
  }

  TerminalSession? _sessionOf(String sessionId) =>
      store.sessions.where((session) => session.id == sessionId).firstOrNull;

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

  void finishResizingPanel() {
    store.reservePanelWidth();
  }
}
