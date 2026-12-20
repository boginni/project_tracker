import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/chat_permission_request_entity.dart';
import '../entities/chat_entry_entity.dart';
import 'tool_command_widget.dart';

class ToolCallTile extends StatelessWidget {
  const ToolCallTile({
    super.key,
    required this.entry,
    required this.isExpanded,
    required this.onToggle,
    required this.onAnswer,
  });

  final ToolChatEntryEntity entry;
  final bool isExpanded;
  final VoidCallback onToggle;
  final void Function(
    ChatPermissionRequestEntity request, {
    required bool isAllowed,
    bool shouldRemember,
  })
  onAnswer;

  @override
  Widget build(BuildContext context) {
    final permission = entry.permission;

    if (permission == null && isExpanded == false) {
      return ToolCommandWidget(entry: entry, onTap: onToggle);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final result = entry.result;

    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolCommandWidget(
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
                        onPressed: () => onAnswer(permission, isAllowed: true),
                        child: Text(context.l10n.allow),
                      ),
                      if (permission.canRemember)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.bolt, size: 16),
                          onPressed: () => onAnswer(
                            permission,
                            isAllowed: true,
                            shouldRemember: true,
                          ),
                          label: Text(context.l10n.always_allow),
                        ),
                      TextButton(
                        onPressed: () => onAnswer(permission, isAllowed: false),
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
