import 'dart:async';

import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/channels/agent_chat_channel.dart';
import '../../../domain/dto/entities/chat_event_entity.dart';
import '../entities/chat_entry_entity.dart';

class AgentChatStore extends ChangeNotifier implements DockTab {
  AgentChatStore({required this.id, required this.title, this.sessionId});

  @override
  final String id;
  @override
  final String title;
  final inputController = TextEditingController();
  final scrollController = ScrollController();
  String? sessionId;
  AgentChatChannel? connection;
  StreamSubscription<ChatEventEntity>? subscription;

  List<ChatEntryEntity> _entries = const [];
  bool _isBusy = false;
  bool _isClosed = false;
  bool _isAutoMode = false;

  bool get isAutoMode => _isAutoMode;

  set isAutoMode(bool value) {
    _isAutoMode = value;
    notifyListeners();
  }

  int? _contextTokens;
  Set<String> _expandedToolIds = {};
  Set<int> _collapsedGroups = {};

  Set<int> get collapsedGroups => _collapsedGroups;

  set collapsedGroups(Set<int> value) {
    _collapsedGroups = value;
    notifyListeners();
  }

  Set<String> get expandedToolIds => _expandedToolIds;

  set expandedToolIds(Set<String> value) {
    _expandedToolIds = value;
    notifyListeners();
  }

  List<ChatEntryEntity> get entries => _entries;

  set entries(List<ChatEntryEntity> value) {
    _entries = value;
    notifyListeners();
  }

  bool get isBusy => _isBusy;

  set isBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  bool get isClosed => _isClosed;

  set isClosed(bool value) {
    _isClosed = value;
    notifyListeners();
  }

  int? get contextTokens => _contextTokens;

  set contextTokens(int? value) {
    _contextTokens = value;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    inputController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
