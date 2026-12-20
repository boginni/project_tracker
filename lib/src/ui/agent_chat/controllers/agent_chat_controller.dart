import 'dart:async';

import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/services.dart';

import '../../../domain/channels/agent_chat_channel.dart';
import '../../../domain/dto/entities/chat_event_entity.dart';
import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import 'agent_chat_store.dart';
import '../entities/chat_entry_entity.dart';
import '../extensions/chat_transcript_extension.dart';

class AgentChatController {
  final Settings settings;
  final AgentChatStore store;

  const AgentChatController(this.settings, {required this.store});

  void attach(AgentChatChannel connection) {
    store
      ..connection = connection
      ..subscription = connection.events.listen(onEvent);
  }

  void replay(List<ChatEventEntity> history) {
    var entries = store.entries;

    for (final event in history) {
      entries = entries.withEvent(event);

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

    store.entries = store.entries.withEvent(event);
  }

  bool send() {
    final text = store.inputController.text.trim();
    final connection = store.connection;

    if (text.isEmpty || connection == null || store.isClosed) {
      return false;
    }

    connection.send(text);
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
