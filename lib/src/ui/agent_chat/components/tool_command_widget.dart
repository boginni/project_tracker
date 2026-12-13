import 'package:flutter/material.dart';

import '../entities/chat_entry_entity.dart';

class ToolCommandWidget extends StatelessWidget {
  const ToolCommandWidget({
    super.key,
    required this.entry,
    required this.onTap,
    this.isExpanded = false,
  });

  final ToolChatEntryEntity entry;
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
