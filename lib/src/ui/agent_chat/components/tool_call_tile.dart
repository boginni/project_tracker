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
    final permission = entry.permission;

    if (permission == null && !isExpanded) {
      return _CommandLine(entry: entry, onTap: onToggle);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final result = entry.result;

    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CommandLine(
            entry: entry,
            onTap: permission == null ? onToggle : null,
            isExpanded: true,
          ),
          if (permission != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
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
          if (result != null && isExpanded)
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
                  result.isEmpty ? '—' : result,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommandLine extends StatelessWidget {
  const _CommandLine({
    required this.entry,
    required this.onTap,
    this.isExpanded = false,
  });

  final ToolChatEntry entry;
  final VoidCallback? onTap;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDone = entry.result != null;
    final color = entry.isError ? colorScheme.error : colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isExpanded ? 12 : 4,
          vertical: isExpanded ? 10 : 3,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: isDone
                  ? Icon(
                      entry.isError ? Icons.error_outline : Icons.chevron_right,
                      size: 14,
                      color: color,
                    )
                  : entry.permission != null
                  ? Icon(
                      Icons.help_outline,
                      size: 14,
                      color: colorScheme.tertiary,
                    )
                  : const SizedBox.square(
                      dimension: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${entry.toolUse.toolName}  ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: entry.toolUse.summary),
                  ],
                ),
                maxLines: isExpanded ? null : 1,
                overflow: isExpanded ? null : TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
