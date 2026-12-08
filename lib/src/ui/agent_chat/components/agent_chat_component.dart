import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../controllers/agent_chat_store.dart';
import '../controllers/chat_entry.dart';
import '../controllers/chat_group.dart';
import 'tool_call_tile.dart';

class AgentChatComponent extends StatelessWidget {
  const AgentChatComponent({
    super.key,
    required this.store,
    required this.onSend,
    required this.onAnswer,
    required this.onToggleTool,
    required this.onToggleGroup,
    required this.onCopy,
    required this.onStop,
    required this.onToggleAutoMode,
  });

  final AgentChatStore store;
  final VoidCallback onSend;
  final void Function(
    ChatPermissionRequestEntity request, {
    required bool allow,
    bool remember,
  })
  onAnswer;
  final ValueSetter<String> onToggleTool;
  final ValueSetter<int> onToggleGroup;
  final ValueSetter<String> onCopy;
  final VoidCallback onStop;
  final VoidCallback onToggleAutoMode;

  static final _markdownMarks = RegExp('[*_`#>]+');

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final groups = const ChatGroupBuilder().build(store.entries);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SelectionArea(
                child: ListView.builder(
                  controller: store.scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: groups.length,
                  itemBuilder: (context, index) =>
                      _group(context, groups[groups.length - 1 - index]),
                ),
              ),
            ),
            _StatusBar(
              store: store,
              onStop: onStop,
              onToggleAutoMode: onToggleAutoMode,
            ),
            _InputBar(store: store, onSend: onSend),
          ],
        );
      },
    );
  }

  Widget _group(BuildContext context, ChatGroup group) {
    final isCollapsed = store.collapsedGroups.contains(group.start);
    final toolCount = group.toolCount;

    return _ChatBubble(
      isUser: group.isUser,
      isCollapsed: isCollapsed,
      preview: [
        group.plainText
            .split('\n')
            .firstWhere(
              (line) => line.trim().isNotEmpty,
              orElse: () => '',
            )
            .replaceAll(_markdownMarks, ''),
        if (toolCount > 0) context.l10n.x_tool_calls(toolCount),
      ].join(' · '),
      onToggle: () => onToggleGroup(group.start),
      onCopy: () => onCopy(group.plainText),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final entry in group.entries) _entry(context, entry)],
      ),
    );
  }

  Widget _entry(BuildContext context, ChatEntry entry) {
    final theme = Theme.of(context);

    return switch (entry) {
      UserChatEntry(:final text) => Text(text),
      AssistantChatEntry(:final text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: MarkdownBody(
          data: text,
          styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
            code: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
          ),
        ),
      ),
      ToolChatEntry() => ToolCallTile(
        entry: entry,
        isExpanded: store.expandedToolIds.contains(entry.toolUse.id),
        onToggle: () => onToggleTool(entry.toolUse.id),
        onAnswer: onAnswer,
      ),
      TurnErrorChatEntry(:final message) => _Notice(
        text: context.l10n.the_turn_failed_x(message),
        isError: true,
      ),
      ClosedChatEntry(:final exitCode, :final errorOutput) => _Notice(
        text: [
          context.l10n.chat_ended_exit_code_x(exitCode),
          if (errorOutput.isNotEmpty) errorOutput,
        ].join('\n'),
        isError: exitCode != 0,
      ),
    };
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          color: isError ? colorScheme.error : colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.store,
    required this.onStop,
    required this.onToggleAutoMode,
  });

  final AgentChatStore store;
  final VoidCallback onStop;
  final VoidCallback onToggleAutoMode;

  @override
  Widget build(BuildContext context) {
    final contextTokens = store.contextTokens;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        spacing: 8,
        children: [
          if (store.isBusy) ...[
            const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            Text(context.l10n.working),
          ],
          const Spacer(),
          Tooltip(
            message: context.l10n.auto_mode_hint,
            child: FilterChip(
              visualDensity: VisualDensity.compact,
              avatar: const Icon(Icons.bolt, size: 16),
              label: Text(context.l10n.auto_mode),
              selected: store.isAutoMode,
              showCheckmark: false,
              onSelected: store.isClosed ? null : (_) => onToggleAutoMode(),
            ),
          ),
          if (contextTokens != null)
            Text(
              context.l10n.x_context(
                NumberFormat.compact(
                  locale: Localizations.localeOf(context).toLanguageTag(),
                ).format(contextTokens),
              ),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          if (store.isBusy)
            TextButton.icon(
              onPressed: onStop,
              icon: const Icon(Icons.stop_circle_outlined),
              label: Text(context.l10n.stop),
            ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.store, required this.onSend});

  final AgentChatStore store;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.enter): onSend,
                  const SingleActivator(LogicalKeyboardKey.numpadEnter): onSend,
                },
                child: TextField(
                  controller: store.inputController,
                  enabled: !store.isClosed,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 8,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: context.l10n.message_the_agent_hint,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.send,
              onPressed: store.isClosed ? null : onSend,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.isUser,
    required this.isCollapsed,
    required this.preview,
    required this.onToggle,
    required this.onCopy,
    required this.child,
  });

  final bool isUser;
  final bool isCollapsed;
  final String preview;
  final VoidCallback onToggle;
  final VoidCallback onCopy;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: isUser ? 0.85 : 0.95,
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
          decoration: BoxDecoration(
            color: isUser
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(isUser ? 14 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    isUser ? Icons.person_outline : Icons.smart_toy_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isUser ? context.l10n.you : context.l10n.agent,
                    style: theme.textTheme.labelMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: context.l10n.copy,
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy),
                  ),
                  IconButton(
                    tooltip: isCollapsed
                        ? context.l10n.expand
                        : context.l10n.collapse,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    onPressed: onToggle,
                    icon: Icon(
                      isCollapsed ? Icons.unfold_more : Icons.unfold_less,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: isCollapsed
                    ? Text(
                        preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      )
                    : child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
