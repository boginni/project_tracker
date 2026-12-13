import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../controllers/agent_chat_store.dart';

class ChatStatusBar extends StatelessWidget {
  const ChatStatusBar({
    super.key,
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
