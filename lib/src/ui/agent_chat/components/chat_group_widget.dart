import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../entities/chat_group_entity.dart';
import 'chat_bubble_widget.dart';
import 'chat_entry_widget.dart';

class ChatGroupWidget extends StatelessWidget {
  const ChatGroupWidget({
    super.key,
    required this.group,
    required this.isCollapsed,
    required this.expandedToolIds,
    required this.onToggle,
    required this.onCopy,
    required this.onToggleTool,
    required this.onAnswer,
  });

  final ChatGroupEntity group;
  final bool isCollapsed;
  final Set<String> expandedToolIds;
  final ValueSetter<int> onToggle;
  final ValueSetter<String> onCopy;
  final ValueSetter<String> onToggleTool;
  final void Function(
    ChatPermissionRequestEntity request, {
    required bool isAllowed,
    bool shouldRemember,
  })
  onAnswer;

  @override
  Widget build(BuildContext context) {
    final toolCount = group.toolCount;

    return ChatBubbleWidget(
      isUser: group.isUser,
      isCollapsed: isCollapsed,
      preview: [
        group.plainText
            .split('\n')
            .firstWhere(
              (line) => line.trim().isNotEmpty,
              orElse: () => '',
            )
            .replaceAll(RegExp('[*_`#>]+'), ''),
        if (toolCount > 0) context.l10n.x_tool_calls(toolCount),
      ].join(' · '),
      onToggle: () => onToggle(group.start),
      onCopy: () => onCopy(group.plainText),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final chatEntry in group.entries)
            ChatEntryWidget(
              entry: chatEntry,
              expandedToolIds: expandedToolIds,
              onToggleTool: onToggleTool,
              onAnswer: onAnswer,
            ),
        ],
      ),
    );
  }
}
