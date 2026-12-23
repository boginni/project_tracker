import 'dart:async';

import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/widgets.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../entities/chat_activity_enum.dart';
import '../entities/chat_entry_entity.dart';

class AgentChatStore extends ChangeNotifier implements DockTab {
  AgentChatStore({
    required this.id,
    required String title,
    this.sessionId,
    this.workingDirectory,
    this.isFromBroadcast = false,
  }) : _title = title;

  @override
  final String id;
  final String? workingDirectory;

  /// Started by a broadcast, which the agents page lists apart.
  final bool isFromBroadcast;
  final inputController = TextEditingController();
  final renameController = TextEditingController();
  final scrollController = ScrollController();
  String? sessionId;
  String? model;
  bool isRenamed = false;

  List<ChatEventEntity> unsavedEvents = [];
  Future<Result<void>> historySaving = Future.value(const Result.success(null));
  AgentChatChannel? connection;
  StreamSubscription<ChatEventEntity>? subscription;

  List<ChatEntryEntity> _entries = const [];
  bool _isBusy = false;
  bool _isClosed = false;
  bool _isAutoMode = false;

  ProjectIdentityEntity? _project;
  String _title;
  bool _isRenaming = false;
  int? _earlierHistoryEnd;
  bool _isLoadingEarlier = false;

  int? get earlierHistoryEnd => _earlierHistoryEnd;

  set earlierHistoryEnd(int? value) {
    _earlierHistoryEnd = value;
    notifyListeners();
  }

  bool get isLoadingEarlier => _isLoadingEarlier;

  set isLoadingEarlier(bool value) {
    _isLoadingEarlier = value;
    notifyListeners();
  }

  bool get isRenaming => _isRenaming;

  set isRenaming(bool value) {
    _isRenaming = value;
    notifyListeners();
  }

  @override
  String get title => _title;

  set title(String value) {
    _title = value;
    notifyListeners();
  }

  ProjectIdentityEntity? get project => _project;

  set project(ProjectIdentityEntity? value) {
    _project = value;
    notifyListeners();
  }

  ChatActivityEnum get activity {
    if (_isClosed) {
      return ChatActivityEnum.ended;
    }

    final isAsking = _entries.any(
      (chatEntry) =>
          chatEntry is ToolChatEntryEntity && chatEntry.permission != null,
    );

    if (isAsking) {
      return ChatActivityEnum.waitingForAnswer;
    }

    return _isBusy ? ChatActivityEnum.working : ChatActivityEnum.idle;
  }

  /// The last thing the agent said or did, on one line.
  String get latestLine {
    for (final chatEntry in _entries.reversed) {
      final lines = _textOf(
        chatEntry,
      ).trim().split('\n').where((line) => line.isNotEmpty);

      if (lines.isNotEmpty) {
        return lines.last.trim();
      }
    }

    return '';
  }

  String _textOf(ChatEntryEntity chatEntry) => switch (chatEntry) {
    AssistantChatEntryEntity(:final text) => text,
    ToolChatEntryEntity(:final toolUse) =>
      '${toolUse.toolName} ${toolUse.summary}',
    UserChatEntryEntity(:final text) => text,
    TurnErrorChatEntryEntity(:final message) => message,
    ClosedChatEntryEntity(:final errorOutput) => errorOutput,
  };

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
    renameController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
