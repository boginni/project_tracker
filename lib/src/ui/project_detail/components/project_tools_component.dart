import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'open_in_menu_widget.dart';

/// The project page's app bar buttons that start something in the project.
class ProjectToolsComponent extends StatelessWidget {
  const ProjectToolsComponent({
    super.key,
    required this.onOpenChat,
    required this.onOpenClaude,
    required this.onOpenTerminal,
    required this.onOpenInFiles,
    required this.onOpenInAndroidStudio,
    required this.onOpenInTerminalApp,
    required this.onRemove,
  });

  final VoidCallback onOpenChat;
  final VoidCallback onOpenClaude;
  final VoidCallback onOpenTerminal;
  final VoidCallback onOpenInFiles;
  final VoidCallback onOpenInAndroidStudio;
  final VoidCallback onOpenInTerminalApp;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.l10n.chat_with_the_agent,
          onPressed: onOpenChat,
          icon: const Icon(Icons.forum_outlined),
        ),
        IconButton(
          tooltip: context.l10n.ask_the_agent_here,
          onPressed: onOpenClaude,
          icon: const Icon(Icons.auto_awesome),
        ),
        IconButton(
          tooltip: context.l10n.open_terminal_here,
          onPressed: onOpenTerminal,
          icon: const Icon(Icons.terminal),
        ),
        OpenInMenuWidget(
          onOpenInFiles: onOpenInFiles,
          onOpenInAndroidStudio: onOpenInAndroidStudio,
          onOpenInTerminalApp: onOpenInTerminalApp,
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
