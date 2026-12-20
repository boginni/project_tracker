import 'package:flutter/material.dart';

import '../settings/components/app_settings_dialog.dart';
import 'controller/shell_controller.dart';
import 'controller/shell_rail_destination_enum.dart';
import 'controller/shell_tab_enum.dart';
import 'shell_others_bar.dart';
import 'shell_navigation_bar.dart';
import 'shell_tab_page.dart';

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
    controller.init();
  }

  Future<void> openSettings() async {
    controller.settingsController.init();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AppSettingsDialog(
          controller: controller.settingsController,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller.store,
      builder: (context, tab, child) {
        return Scaffold(
          body: Row(
            children: [
              ShellNavigationBar(
                selectedIndex: tab.destination.index,
                onSelected: (index) => controller.selectDestination(
                  ShellRailDestinationEnum.values[index],
                ),
                onOpenSettings: openSettings,
                onToggleTerminals: controller.toggleTerminals,
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (tab.destination == ShellRailDestinationEnum.others) ...[
                      ShellOthersBar(
                        tab: tab,
                        onSelected: controller.selectTab,
                      ),
                      const Divider(height: 1),
                    ],
                    Expanded(
                      child: IndexedStack(
                        index: tab.index,
                        children: [
                          for (final page in ShellTabEnum.values)
                            if (controller.store.openedTabs.contains(page))
                              ShellTabPage(
                                controller: controller,
                                shownTab: page,
                              )
                            else
                              const SizedBox.shrink(),
                        ],
                      ),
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
