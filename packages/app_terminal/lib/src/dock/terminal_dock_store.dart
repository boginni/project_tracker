import 'dart:math';

import 'package:flutter/foundation.dart';

import '../session/terminal_session.dart';
import 'dock_section_enum.dart';
import 'dock_tab.dart';

class TerminalDockStore<T extends DockTab> extends ChangeNotifier
    implements ValueListenable<TerminalDockStore<T>> {
  TerminalDockStore();

  static const minPanelWidth = 320.0;
  static const maxPanelWidth = 1400.0;
  static const minPageWidth = 400.0;

  @override
  TerminalDockStore<T> get value => this;

  final List<TerminalSession> _sessions = [];
  final List<T> _tabs = [];
  final Map<String, int> _exitCodes = {};
  final Map<String, String> _runCommands = {};
  final Map<DockSectionEnum, String> _activeIds = {};
  DockSectionEnum _section = DockSectionEnum.agents;
  bool _isOpen = false;
  final ValueNotifier<double> _panelWidth = ValueNotifier(640);
  final ValueNotifier<double> _reservedWidth = ValueNotifier(0);
  Object? _failure;

  List<TerminalSession> get sessions => List.unmodifiable(_sessions);

  List<T> get tabs => List.unmodifiable(_tabs);

  DockSectionEnum get section => _section;

  List<TerminalSession> sessionsIn(DockSectionEnum section) => [
    for (final session in _sessions)
      if (sectionOf(session.id) == section) session,
  ];

  List<T> tabsIn(DockSectionEnum section) =>
      section == DockSectionEnum.agents ? tabs : const [];

  DockSectionEnum sectionOf(String id) => _runCommands.containsKey(id)
      ? DockSectionEnum.runs
      : DockSectionEnum.agents;

  T? get activeTab =>
      _tabs.where((tab) => tab.id == activeSessionId).firstOrNull;

  String? get activeSessionId => _activeIds[_section];

  TerminalSession? get activeSession =>
      _sessions.where((session) => session.id == activeSessionId).firstOrNull;

  bool get isOpen => _isOpen;

  double get panelWidth => _panelWidth.value;

  /// Apart from the store's own notifications, so dragging the edge doesn't
  /// rebuild the terminal on every pointer move.
  ValueListenable<double> get panelWidthListenable => _panelWidth;

  /// What the pages leave free for the panel: zero while it is closed, and
  /// behind [panelWidth] while its edge is dragged, so the pages aren't laid out
  /// on every pointer move.
  ValueListenable<double> get reservedWidthListenable => _reservedWidth;

  double fittedWidth(double width, {required double windowWidth}) =>
      min(width, max(minPanelWidth, windowWidth - minPageWidth));

  Object? get failure => _failure;

  int? exitCodeOf(String sessionId) => _exitCodes[sessionId];

  String? runCommandOf(String sessionId) => _runCommands[sessionId];

  set isOpen(bool value) {
    _isOpen = value;
    reservePanelWidth();
    notifyListeners();
  }

  set panelWidth(double value) {
    _panelWidth.value = value.clamp(minPanelWidth, maxPanelWidth);
  }

  void reservePanelWidth() {
    _reservedWidth.value = _isOpen ? panelWidth : 0;
  }

  set failure(Object? value) {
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

  void addSession(TerminalSession session, {String? runCommand}) {
    _sessions.add(session);

    if (runCommand != null) {
      _runCommands[session.id] = runCommand;
    }

    _section = sectionOf(session.id);
    _activeIds[_section] = session.id;
    _failure = null;
    _isOpen = true;
    reservePanelWidth();
    notifyListeners();
  }

  void removeSession(String sessionId) {
    final section = sectionOf(sessionId);

    _sessions.removeWhere((session) => session.id == sessionId);
    _exitCodes.remove(sessionId);
    _runCommands.remove(sessionId);
    _replaceActive(section, sessionId);
    notifyListeners();
  }

  /// The agents section goes back to its cards; runs show the next one.
  void _replaceActive(DockSectionEnum section, String removedId) {
    if (_activeIds[section] != removedId) {
      return;
    }

    if (section == DockSectionEnum.agents) {
      _activeIds.remove(section);
      return;
    }

    final nextId =
        sessionsIn(section).lastOrNull?.id ?? tabsIn(section).lastOrNull?.id;

    if (nextId == null) {
      _activeIds.remove(section);
    } else {
      _activeIds[section] = nextId;
    }
  }

  void showAgents() {
    _section = DockSectionEnum.agents;
    _activeIds.remove(DockSectionEnum.agents);
    notifyListeners();
  }

  void addTab(T tab, {bool isShown = true}) {
    _tabs.add(tab);
    _section = DockSectionEnum.agents;

    if (isShown) {
      _activeIds[_section] = tab.id;
    }

    _failure = null;
    _isOpen = true;
    reservePanelWidth();
    notifyListeners();
  }

  void removeTab(String tabId) {
    _tabs.removeWhere((tab) => tab.id == tabId);
    _replaceActive(DockSectionEnum.agents, tabId);

    notifyListeners();
  }

  void markExited(String sessionId, int exitCode) {
    _exitCodes[sessionId] = exitCode;
    notifyListeners();
  }

  @override
  void dispose() {
    _panelWidth.dispose();
    _reservedWidth.dispose();
    super.dispose();
  }
}
