import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../controllers/chat_entry.dart';

class ToolCallTile extends StatelessWidget {
  const ToolCallTile({
    super.key,
    required this.entry,
    required this.isExpanded,
    required this.onToggle,
    required this.onAnswer,
  });

  final ToolChatEntry entry;
  final bool isExpanded;
  final VoidCallback onToggle;
  final void Function(
    ChatPermissionRequestEntity request, {
    required bool allow,
    bool remember,
  })
  onAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final permission = entry.permission;
    final result = entry.result;
    final isDone = result != null;

    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            onTap: isDone ? onToggle : null,
            leading: isDone
                ? Icon(
                    entry.isError ? Icons.error_outline : Icons.check,
                    size: 18,
                    color: entry.isError
                        ? colorScheme.error
                        : colorScheme.primary,
                  )
                : permission != null
                ? Icon(
                    Icons.help_outline,
                    size: 18,
                    color: colorScheme.tertiary,
                  )
                : const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
            title: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${entry.toolUse.toolName}  ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: entry.toolUse.summary,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: isDone
                ? Icon(isExpanded ? Icons.expand_less : Icons.expand_more)
                : null,
          ),
          if (permission != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    context.l10n.wants_to_use_x(permission.toolName),
                    style: theme.textTheme.labelLarge,
                  ),
                  if (permission.description != entry.toolUse.summary)
                    Text(permission.description),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        onPressed: () => onAnswer(permission, allow: true),
                        child: Text(context.l10n.allow),
                      ),
                      if (permission.canRemember)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.bolt, size: 16),
                          onPressed: () =>
                              onAnswer(permission, allow: true, remember: true),
                          label: Text(context.l10n.always_allow),
                        ),
                      TextButton(
                        onPressed: () => onAnswer(permission, allow: false),
                        child: Text(context.l10n.deny),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          if (isDone && isExpanded)
            Container(
              constraints: const BoxConstraints(maxHeight: 320),
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  result,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
