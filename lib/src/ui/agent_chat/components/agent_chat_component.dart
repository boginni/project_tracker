import 'package:flutter/material.dart';
import 'package:feature_agent/feature_agent.dart';

import '../controllers/agent_chat_store.dart';
import '../entities/chat_group_entity.dart';
import 'chat_earlier_button_widget.dart';
import 'chat_group_widget.dart';
import 'chat_input_bar.dart';
import 'chat_project_tile_widget.dart';
import 'chat_status_bar.dart';

class AgentChatComponent extends StatelessWidget {
  const AgentChatComponent({
    super.key,
    required this.store,
    required this.onSend,
    required this.onSendAndStay,
    required this.onAnswer,
    required this.onToggleTool,
    required this.onToggleGroup,
    required this.onCopy,
    required this.onLoadEarlier,
    required this.onStop,
    required this.onToggleAutoMode,
  });

  final AgentChatStore store;
  final VoidCallback onSend;
  final VoidCallback onSendAndStay;
  final void Function(
    ChatPermissionRequestEntity request, {
    required bool isAllowed,
    bool shouldRemember,
  })
  onAnswer;
  final ValueSetter<String> onToggleTool;
  final ValueSetter<int> onToggleGroup;
  final ValueSetter<String> onCopy;
  final VoidCallback onLoadEarlier;
  final VoidCallback onStop;
  final VoidCallback onToggleAutoMode;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final groups = ChatGroupEntity.groupsOf(store.entries);
        final hasEarlier = store.earlierHistoryEnd != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SelectionArea(
                child: ListView.builder(
                  controller: store.scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: groups.length + (hasEarlier ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == groups.length) {
                      return ChatEarlierButtonWidget(
                        isLoading: store.isLoadingEarlier,
                        onPressed: onLoadEarlier,
                      );
                    }

                    final group = groups[groups.length - 1 - index];

                    return ChatGroupWidget(
                      group: group,
                      isCollapsed: store.collapsedGroups.contains(group.start),
                      expandedToolIds: store.expandedToolIds,
                      onToggle: onToggleGroup,
                      onCopy: onCopy,
                      onToggleTool: onToggleTool,
                      onAnswer: onAnswer,
                    );
                  },
                ),
              ),
            ),
            ChatStatusBar(
              store: store,
              onStop: onStop,
              onToggleAutoMode: onToggleAutoMode,
            ),
            const Divider(height: 1),
            ChatProjectTileWidget(
              project: store.project,
              workingDirectory: store.workingDirectory,
              fallbackTitle: store.title,
            ),
            ChatInputBar(
              store: store,
              onSend: onSend,
              onSendAndStay: onSendAndStay,
            ),
          ],
        );
      },
    );
  }
}
