import 'dart:async';

import 'package:flutter/services.dart';

import '../../../domain/dto/entities/chat_event_entity.dart';
import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../../../domain/dto/entities/chat_settings_entity.dart';
import '../../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../../domain/repositories/agent_chat_repository.dart';
import '../../../domain/repositories/chat_settings_repository.dart';
import 'agent_chat_store.dart';
import 'chat_entry.dart';
import 'chat_transcript_reducer.dart';

class AgentChatController {
  final ChatSettingsRepository settingsRepository;
  final AgentChatStore store;

  const AgentChatController(this.settingsRepository, {required this.store});

  static const _reducer = ChatTranscriptReducer();

  void attach(AgentChatConnection connection) {
    store
      ..connection = connection
      ..subscription = connection.events.listen(onEvent);
  }

  void replay(List<ChatEventEntity> history) {
    var entries = store.entries;

    for (final event in history) {
      entries = _reducer.apply(entries, event);

      if (event case ChatTurnFinishedEventEntity(:final contextTokens?)) {
        store.contextTokens = contextTokens;
      }
    }

    store.entries = entries;
  }

  void onEvent(ChatEventEntity event) {
    switch (event) {
      case ChatStartedEventEntity(:final sessionId) when sessionId.isNotEmpty:
        store.sessionId = sessionId;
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

    store.entries = _reducer.apply(store.entries, event);
  }

  void send() {
    final text = store.inputController.text.trim();
    final connection = store.connection;

    if (text.isEmpty || connection == null || store.isClosed) {
      return;
    }

    connection.send(text);
    store.inputController.clear();
    store
      ..entries = [...store.entries, UserChatEntry(text)]
      ..isBusy = true;
  }

  void answer(
    ChatPermissionRequestEntity request, {
    required bool allow,
    bool remember = false,
  }) {
    store.connection?.answerPermission(
      request.id,
      allow: allow,
      remember: remember,
    );
    store.entries = _reducer.answered(store.entries, request.id);

    if (allow && remember) {
      store.isAutoMode = true;
      unawaited(_rememberMode(ChatPermissionModeEnum.auto));
    }
  }

  void toggleAutoMode() {
    final connection = store.connection;

    if (connection == null || store.isClosed) {
      return;
    }

    final enabled = !store.isAutoMode;

    connection.setAutoMode(enabled: enabled);
    store.isAutoMode = enabled;
    unawaited(
      _rememberMode(
        enabled ? ChatPermissionModeEnum.auto : ChatPermissionModeEnum.ask,
      ),
    );
  }

  Future<void> _rememberMode(ChatPermissionModeEnum mode) async {
    final result = await settingsRepository.saveChatSettings(
      ChatSettingsEntity(permissionMode: mode),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void toggleToolOutput(String toolUseId) {
    final expanded = {...store.expandedToolIds};

    if (!expanded.remove(toolUseId)) {
      expanded.add(toolUseId);
    }

    store.expandedToolIds = expanded;
  }

  void toggleGroup(int groupStart) {
    final collapsed = {...store.collapsedGroups};

    if (!collapsed.remove(groupStart)) {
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
