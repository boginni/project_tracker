import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class OpenInMenuWidget extends StatelessWidget {
  const OpenInMenuWidget({
    super.key,
    required this.onOpenInFiles,
    required this.onOpenInAndroidStudio,
    required this.onOpenInTerminalApp,
  });

  final VoidCallback onOpenInFiles;
  final VoidCallback onOpenInAndroidStudio;
  final VoidCallback onOpenInTerminalApp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.folder_open_outlined),
          onPressed: onOpenInFiles,
          child: Text(l10n.files),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.android),
          onPressed: onOpenInAndroidStudio,
          child: Text(l10n.android_studio),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.terminal),
          onPressed: onOpenInTerminalApp,
          child: Text(l10n.terminal),
        ),
      ],
      builder: (context, menu, child) {
        return TextButton.icon(
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.open_in_new),
          label: Text(l10n.open_in),
        );
      },
    );
  }
}
