import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ShellNavigationBar extends StatelessWidget {
  const ShellNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onOpenSettings,
    required this.onToggleTerminals,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onOpenSettings;
  final VoidCallback onToggleTerminals;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      labelType: NavigationRailLabelType.all,
      trailing: Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                IconButton(
                  tooltip: context.l10n.settings,
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
                IconButton(
                  tooltip: '${context.l10n.agents_drawer} (Ctrl+`)',
                  onPressed: onToggleTerminals,
                  icon: const Icon(Icons.terminal),
                ),
              ],
            ),
          ),
        ),
      ),
      onDestinationSelected: onSelected,
      destinations: [
        NavigationRailDestination(
          icon: const Icon(Icons.smart_toy_outlined),
          selectedIcon: const Icon(Icons.smart_toy),
          label: Text(context.l10n.agents),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.folder_outlined),
          selectedIcon: const Icon(Icons.folder),
          label: Text(context.l10n.projects),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.more_horiz),
          selectedIcon: const Icon(Icons.more_horiz),
          label: Text(context.l10n.others),
        ),
      ],
    );
  }
}
