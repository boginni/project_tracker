import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../entities/chat_entry_entity.dart';
import 'chat_notice_widget.dart';
import 'tool_call_tile.dart';

class ChatEntryWidget extends StatelessWidget {
  const ChatEntryWidget({
    super.key,
    required this.entry,
    required this.expandedToolIds,
    required this.onToggleTool,
    required this.onAnswer,
  });

  final ChatEntryEntity entry;
  final Set<String> expandedToolIds;
  final ValueSetter<String> onToggleTool;
  final void Function(
    ChatPermissionRequestEntity request, {
    required bool isAllowed,
    bool shouldRemember,
  })
  onAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return switch (entry) {
      UserChatEntryEntity(:final text) => Text(text),
      AssistantChatEntryEntity(:final text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: MarkdownBody(
          data: text,
          styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
            code: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
          ),
        ),
      ),
      final ToolChatEntryEntity toolEntry => ToolCallTile(
        entry: toolEntry,
        isExpanded: expandedToolIds.contains(toolEntry.toolUse.id),
        onToggle: () => onToggleTool(toolEntry.toolUse.id),
        onAnswer: onAnswer,
      ),
      TurnErrorChatEntryEntity(:final message) => ChatNoticeWidget(
        text: context.l10n.the_turn_failed_x(message),
        isError: true,
      ),
      ClosedChatEntryEntity(:final exitCode, :final errorOutput) =>
        ChatNoticeWidget(
          text: [
            context.l10n.chat_ended_exit_code_x(exitCode),
            if (errorOutput.isNotEmpty) errorOutput,
          ].join('\n'),
          isError: exitCode != 0,
        ),
    };
  }
}
