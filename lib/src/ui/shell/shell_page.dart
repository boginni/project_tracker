import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../agents/pages/agents_page.dart';
import '../settings/settings_route.dart';
import '../features/pages/features_page.dart';
import '../harness/pages/harness_page.dart';
import '../proposals/pages/proposals_page.dart';
import '../versions/pages/versions_page.dart';
import '../projects/pages/projects_page.dart';
import '../principles/pages/principles_page.dart';
import '../syncs/pages/syncs_page.dart';
import 'controller/shell_controller.dart';
import 'controller/shell_tab_enum.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({
    required this.controller,
    super.key,
  });

  final ShellController controller;

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  ShellController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  @override
  void dispose() {
    controller.stopWatchingChanges();
    super.dispose();
  }

  void init() {
    controller.startWatchingChanges();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller.store,
      builder: (context, tab, child) {
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: tab.index,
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
                            onPressed: controller.toggleTerminals,
                            icon: const Icon(Icons.terminal),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                onDestinationSelected: (index) => controller.selectTab(
                  ShellTabEnum.values[index],
                ),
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
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: IndexedStack(
                  index: tab.index,
                  children: [
                    ProjectsPage(
                      controller: controller.projectsController,
                    ),
                    HarnessPage(
                      controller: controller.harnessController,
                    ),
                    FeaturesPage(
                      controller: controller.featuresController,
                    ),
                    PrinciplesPage(
                      controller: controller.principlesController,
                    ),
                    ProposalsPage(
                      controller: controller.proposalsController,
                    ),
                    SyncsPage(
                      controller: controller.syncsController,
                    ),
                    VersionsPage(
                      controller: controller.versionsController,
                    ),
                    AgentsPage(
                      controller: controller.agentsController,
                      isVisible: tab == ShellTabEnum.agents,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
