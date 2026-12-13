import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import '../settings/settings_route.dart';

class ShellNavigationBar extends StatelessWidget {
  const ShellNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onToggleTerminals,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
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
                  onPressed: () => context.pushRoute(SettingsRoute()),
                  icon: const Icon(Icons.settings_outlined),
                ),
                IconButton(
                  tooltip: '${context.l10n.terminals} (Ctrl+`)',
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
          icon: const Icon(Icons.folder_outlined),
          selectedIcon: const Icon(Icons.folder),
          label: Text(context.l10n.projects),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.account_tree_outlined),
          selectedIcon: const Icon(Icons.account_tree),
          label: Text(context.l10n.harness),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.hub_outlined),
          selectedIcon: const Icon(Icons.hub),
          label: Text(context.l10n.features),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.lightbulb_outline),
          selectedIcon: const Icon(Icons.lightbulb),
          label: Text(context.l10n.principles),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.description_outlined),
          selectedIcon: const Icon(Icons.description),
          label: Text(context.l10n.proposals),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.sync_alt_outlined),
          selectedIcon: const Icon(Icons.sync_alt),
          label: Text(context.l10n.sync),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.history_outlined),
          selectedIcon: const Icon(Icons.history),
          label: Text(context.l10n.versions),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.smart_toy_outlined),
          selectedIcon: const Icon(Icons.smart_toy),
          label: Text(context.l10n.agents),
        ),
      ],
    );
  }
}
