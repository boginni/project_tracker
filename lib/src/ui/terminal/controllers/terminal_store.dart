import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../agent_chat/controllers/agent_chat_store.dart';
import 'dock_section_enum.dart';

class TerminalStore extends ChangeNotifier
    implements ValueListenable<TerminalStore> {
  TerminalStore();

  static const minPanelWidth = 320.0;
  static const maxPanelWidth = 1400.0;

  @override
  TerminalStore get value => this;

  final List<TerminalSession> _sessions = [];
  final List<AgentChatStore> _chats = [];
  final Map<String, int> _exitCodes = {};
  final Map<String, String> _flutterRunCommands = {};
  final Map<DockSectionEnum, String> _activeIds = {};
  DockSectionEnum _section = DockSectionEnum.agents;
  bool _isOpen = false;
  double _panelWidth = 640;
  Failure? _failure;

  List<TerminalSession> get sessions => List.unmodifiable(_sessions);

  List<AgentChatStore> get chats => List.unmodifiable(_chats);

  DockSectionEnum get section => _section;

  List<TerminalSession> sessionsIn(DockSectionEnum section) => [
    for (final session in _sessions)
      if (sectionOf(session.id) == section) session,
  ];

  List<AgentChatStore> chatsIn(DockSectionEnum section) =>
      section == DockSectionEnum.agents ? chats : const [];

  DockSectionEnum sectionOf(String id) => _flutterRunCommands.containsKey(id)
      ? DockSectionEnum.runs
      : DockSectionEnum.agents;

  AgentChatStore? get activeChat =>
      _chats.where((chat) => chat.id == activeSessionId).firstOrNull;

  String? get activeSessionId => _activeIds[_section];

  TerminalSession? get activeSession =>
      _sessions.where((session) => session.id == activeSessionId).firstOrNull;

  bool get isOpen => _isOpen;

  double get panelWidth => _panelWidth;

  Failure? get failure => _failure;

  int? exitCodeOf(String sessionId) => _exitCodes[sessionId];

  String? flutterRunCommandOf(String sessionId) =>
      _flutterRunCommands[sessionId];

  set isOpen(bool value) {
    _isOpen = value;
    notifyListeners();
  }

  set panelWidth(double value) {
    _panelWidth = value.clamp(minPanelWidth, maxPanelWidth);
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set section(DockSectionEnum value) {
    _section = value;
    notifyListeners();
  }

  set activeSessionId(String? value) {
    if (value == null) {
      _activeIds.remove(_section);
    } else {
      _section = sectionOf(value);
      _activeIds[_section] = value;
    }

    notifyListeners();
  }

  void addSession(TerminalSession session, {String? flutterRunCommand}) {
    _sessions.add(session);

    if (flutterRunCommand != null) {
      _flutterRunCommands[session.id] = flutterRunCommand;
    }

    _section = sectionOf(session.id);
    _activeIds[_section] = session.id;
    _failure = null;
    _isOpen = true;
    notifyListeners();
  }

  void removeSession(String sessionId) {
    final section = sectionOf(sessionId);

    _sessions.removeWhere((session) => session.id == sessionId);
    _exitCodes.remove(sessionId);
    _flutterRunCommands.remove(sessionId);
    _replaceActive(section, sessionId);
    notifyListeners();
  }

  void _replaceActive(DockSectionEnum section, String removedId) {
    if (_activeIds[section] != removedId) {
      return;
    }

    final next =
        sessionsIn(section).lastOrNull?.id ?? chatsIn(section).lastOrNull?.id;

    if (next == null) {
      _activeIds.remove(section);
    } else {
      _activeIds[section] = next;
    }
  }

  void addChat(AgentChatStore chat) {
    _chats.add(chat);
    _section = DockSectionEnum.agents;
    _activeIds[_section] = chat.id;
    _failure = null;
    _isOpen = true;
    notifyListeners();
  }

  void removeChat(String chatId) {
    _chats.removeWhere((chat) => chat.id == chatId);
    _replaceActive(DockSectionEnum.agents, chatId);

    notifyListeners();
  }

  void markExited(String sessionId, int exitCode) {
    _exitCodes[sessionId] = exitCode;
    notifyListeners();
  }
}
