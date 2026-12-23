import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/services.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../../domain/settings/project_tracker_settings.dart';
import 'agent_chat_store.dart';
import '../entities/chat_entry_entity.dart';
import '../extensions/chat_transcript_extension.dart';

class AgentChatController {
  final Settings settings;
  final AgentChatHistoryRepository history;
  final AgentProviderEntity provider;
  final AgentChatStore store;

  const AgentChatController(
    this.settings,
    this.history,
    this.provider, {
    required this.store,
  });

  void attach(AgentChatChannel connection) {
    store
      ..connection = connection
      ..subscription = connection.events.listen(onEvent);
  }

  void replay(List<ChatEventEntity> events) {
    var entries = store.entries;

    for (final event in events) {
      entries = entries.withEvent(event);

      if (event case ChatTurnFinishedEventEntity(:final contextTokens?)) {
        store.contextTokens = contextTokens;
      }
    }

    store.entries = entries;
  }

  void onEvent(ChatEventEntity event) {
    switch (event) {
      case ChatStartedEventEntity(:final sessionId, :final model)
          when sessionId.isNotEmpty:
        store
          ..sessionId = sessionId
          ..model = model;
        unawaited(_saveRecord(sessionId));
      case ChatTurnFinishedEventEntity(:final contextTokens):
        store
          ..isBusy = false
          ..contextTokens = contextTokens ?? store.contextTokens;
      case ChatClosedEventEntity():
        store
          ..isBusy = false
          ..isClosed = true;
      default:
        break;
    }

    store.entries = store.entries.withEvent(event);
    _rememberEvent(event);
  }

  void _rememberEvent(ChatEventEntity event) {
    final isPassing =
        event is ChatTextDeltaEventEntity ||
        event is ChatPermissionRequestEventEntity;

    if (isPassing) {
      return;
    }

    store.unsavedEvents = [...store.unsavedEvents, event];

    final isEndOfStep = switch (event) {
      ChatStartedEventEntity() ||
      ChatTurnFinishedEventEntity() ||
      ChatClosedEventEntity() => true,
      _ => false,
    };

    if (isEndOfStep) {
      _saveHistory();
    }
  }

  void _saveHistory() {
    final sessionId = store.sessionId;
    final events = store.unsavedEvents;

    if (sessionId == null || events.isEmpty) {
      return;
    }

    store
      ..unsavedEvents = []
      ..historySaving = store.historySaving.then(
        (_) => history.appendEvents(sessionId, events),
      );
    unawaited(store.historySaving.then(_throwIfFailed));
  }

  void adoptHistory(List<ChatEventEntity> events) {
    final sessionId = store.sessionId;

    if (sessionId == null || events.isEmpty) {
      return;
    }

    store.historySaving = store.historySaving.then(
      (_) => history.appendEvents(sessionId, events),
    );
    unawaited(store.historySaving.then(_throwIfFailed));
  }

  Future<void> loadEarlier() async {
    final sessionId = store.sessionId;
    final end = store.earlierHistoryEnd;

    final hasNothingToLoad = sessionId == null || end == null;

    if (hasNothingToLoad || store.isLoadingEarlier) {
      return;
    }

    store.isLoadingEarlier = true;
    final pageResult = await history.events(sessionId, end: end);

    store.isLoadingEarlier = false;

    if (pageResult.isFailure) {
      pageResult.failure.throwError();
    }

    var earlier = const <ChatEntryEntity>[];

    for (final event in pageResult.success.events) {
      earlier = earlier.withEvent(event);
    }

    store
      ..collapsedGroups = {
        for (final group in store.collapsedGroups) group + earlier.length,
      }
      ..entries = [...earlier, ...store.entries]
      ..earlierHistoryEnd = pageResult.success.hasEarlier
          ? pageResult.success.start
          : null;
  }

  Future<void> _saveRecord(String sessionId) async {
    final foundResult = await history.recordOf(sessionId);

    if (foundResult.isFailure) {
      foundResult.failure.throwError();
    }

    final now = DateTime.now();
    final name = store.isRenamed ? store.title : null;
    final record =
        foundResult.success?.copyWith(
          model: store.model,
          name: name,
          updatedAt: now,
        ) ??
        AgentChatRecordEntity(
          sessionId: sessionId,
          providerId: provider.id,
          model: store.model ?? provider.defaultModel,
          name: name ?? '',
          workingDirectory: store.workingDirectory ?? '',
          startedAt: now,
          updatedAt: now,
        );

    _throwIfFailed(await history.saveRecord(record));
  }

  void _throwIfFailed(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void startRenaming() {
    store
      ..renameController.text = store.title
      ..isRenaming = true;
  }

  void cancelRenaming() {
    store.isRenaming = false;
  }

  bool rename() {
    final name = store.renameController.text.trim();

    if (name.isEmpty) return false;

    store
      ..title = name
      ..isRenamed = true
      ..isRenaming = false;

    if (store.sessionId case final sessionId?) {
      unawaited(_saveRecord(sessionId));
    }

    return true;
  }

  bool send() {
    final text = store.inputController.text.trim();
    final connection = store.connection;

    final isChatClosed = connection == null || store.isClosed;

    if (text.isEmpty || isChatClosed) {
      return false;
    }

    connection.send(text);
    _rememberEvent(ChatUserMessageEventEntity(text));
    store.inputController.clear();
    store
      ..entries = [...store.entries, UserChatEntryEntity(text)]
      ..isBusy = true;

    return true;
  }

  void answer(
    ChatPermissionRequestEntity request, {
    required bool isAllowed,
    bool shouldRemember = false,
  }) {
    store.connection?.answerPermission(
      request.id,
      isAllowed: isAllowed,
      shouldRemember: shouldRemember,
    );
    store.entries = store.entries.withAnswered(request.id);

    if (isAllowed && shouldRemember) {
      store.isAutoMode = true;
      _rememberMode(ChatPermissionModeEnum.auto);
    }
  }

  void toggleAutoMode() {
    final connection = store.connection;

    if (connection == null || store.isClosed) {
      return;
    }

    final isEnabled = !store.isAutoMode;

    connection.setAutoMode(isEnabled: isEnabled);
    store.isAutoMode = isEnabled;
    _rememberMode(
      isEnabled ? ChatPermissionModeEnum.auto : ChatPermissionModeEnum.ask,
    );
  }

  void _rememberMode(ChatPermissionModeEnum mode) =>
      settings.set(ProjectTrackerSettings.chatPermissionMode, mode);

  void toggleToolOutput(String toolUseId) {
    final expanded = {...store.expandedToolIds};

    if (expanded.remove(toolUseId) == false) {
      expanded.add(toolUseId);
    }

    store.expandedToolIds = expanded;
  }

  void toggleGroup(int groupStart) {
    final collapsed = {...store.collapsedGroups};

    if (collapsed.remove(groupStart) == false) {
      collapsed.add(groupStart);
    }

    store.collapsedGroups = collapsed;
  }

  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  void interrupt() {
    store.connection?.interrupt();
  }

  void close() {
    store.connection?.close();
  }
}
