import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/chat_activity_enum.dart';

/// Primary while the agent works, greyed out while it is idle or has ended.
class ChatActivityChipWidget extends StatelessWidget {
  const ChatActivityChipWidget({super.key, required this.activity});

  final ChatActivityEnum activity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isActive =
        activity == ChatActivityEnum.working ||
        activity == ChatActivityEnum.waitingForAnswer;
    final background = switch (activity) {
      ChatActivityEnum.working => colorScheme.primary,
      ChatActivityEnum.waitingForAnswer => colorScheme.tertiary,
      _ => colorScheme.onSurface.withValues(alpha: 0.12),
    };

    final foreground = isActive
        ? colorScheme.onPrimary
        : colorScheme.onSurface.withValues(alpha: 0.38);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          switch (activity) {
            ChatActivityEnum.working => context.l10n.working,
            ChatActivityEnum.waitingForAnswer =>
              context.l10n.waiting_for_your_answer,
            ChatActivityEnum.idle => context.l10n.idle,
            ChatActivityEnum.ended => context.l10n.ended,
          },
          style: theme.textTheme.labelSmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
