import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import 'terminal_session.dart';

class TerminalStore extends ChangeNotifier
    implements ValueListenable<TerminalStore> {
  TerminalStore();

  static const minPanelWidth = 320.0;
  static const maxPanelWidth = 1400.0;

  @override
  TerminalStore get value => this;

  final List<TerminalSession> _sessions = [];
  final Map<String, int> _exitCodes = {};
  String? _activeSessionId;
  bool _isOpen = false;
  double _panelWidth = 640;
  Failure? _failure;

  List<TerminalSession> get sessions => List.unmodifiable(_sessions);

  String? get activeSessionId => _activeSessionId;

  TerminalSession? get activeSession {
    for (final session in _sessions) {
      if (session.id == _activeSessionId) {
        return session;
      }
    }

    return null;
  }

  bool get isOpen => _isOpen;

  double get panelWidth => _panelWidth;

  Failure? get failure => _failure;

  int? exitCodeOf(String sessionId) => _exitCodes[sessionId];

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

  set activeSessionId(String? value) {
    _activeSessionId = value;
    notifyListeners();
  }

  void addSession(TerminalSession session) {
    _sessions.add(session);
    _activeSessionId = session.id;
    _failure = null;
    _isOpen = true;
    notifyListeners();
  }

  void removeSession(String sessionId) {
    _sessions.removeWhere((session) => session.id == sessionId);
    _exitCodes.remove(sessionId);

    if (_activeSessionId == sessionId) {
      _activeSessionId = _sessions.lastOrNull?.id;
    }

    notifyListeners();
  }

  void markExited(String sessionId, int exitCode) {
    _exitCodes[sessionId] = exitCode;
    notifyListeners();
  }
}
