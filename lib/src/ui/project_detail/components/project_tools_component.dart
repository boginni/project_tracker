import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// The project page's app bar buttons that start something in the project.
class ProjectToolsComponent extends StatelessWidget {
  const ProjectToolsComponent({
    super.key,
    required this.onOpenChat,
    required this.onOpenClaude,
    required this.onOpenTerminal,
    required this.onOpenInAndroidStudio,
    required this.onRemove,
  });

  final VoidCallback onOpenChat;
  final VoidCallback onOpenClaude;
  final VoidCallback onOpenTerminal;
  final VoidCallback onOpenInAndroidStudio;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.l10n.chat_with_claude,
          onPressed: onOpenChat,
          icon: const Icon(Icons.forum_outlined),
        ),
        IconButton(
          tooltip: context.l10n.ask_claude_here,
          onPressed: onOpenClaude,
          icon: const Icon(Icons.auto_awesome),
        ),
        IconButton(
          tooltip: context.l10n.open_terminal_here,
          onPressed: onOpenTerminal,
          icon: const Icon(Icons.terminal),
        ),
        IconButton(
          tooltip: context.l10n.open_in_android_studio,
          onPressed: onOpenInAndroidStudio,
          icon: const Icon(Icons.android),
        ),
        IconButton(
          tooltip: context.l10n.remove_project,
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }
}
