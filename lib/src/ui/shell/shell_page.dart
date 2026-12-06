import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../harness/pages/harness_page.dart';
import '../versions/pages/versions_page.dart';
import '../projects/pages/projects_page.dart';
import '../rules/pages/rules_page.dart';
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

  StreamSubscription<Result<void>>? changesSubscription;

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
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }

  void init() {
    changesSubscription = controller.watchChanges().listen(onChanges);
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(controller.refresh());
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
                      child: IconButton(
                        tooltip: '${context.l10n.terminals} (Ctrl+`)',
                        onPressed: controller.toggleTerminals,
                        icon: const Icon(Icons.terminal),
                      ),
                    ),
                  ),
                ),
                onDestinationSelected: (index) => controller.selectTab(
                  ShellTab.values[index],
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
                    icon: const Icon(Icons.rule_outlined),
                    selectedIcon: const Icon(Icons.rule),
                    label: Text(context.l10n.rules),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.history_outlined),
                    selectedIcon: const Icon(Icons.history),
                    label: Text(context.l10n.versions),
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
                    RulesPage(
                      controller: controller.rulesController,
                    ),
                    VersionsPage(
                      controller: controller.versionsController,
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
