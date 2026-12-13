import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ChatBubbleWidget extends StatelessWidget {
  const ChatBubbleWidget({
    super.key,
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
