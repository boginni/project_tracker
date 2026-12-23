import 'package:flutter/material.dart';
import '../agents/pages/agents_page.dart';
import '../wakatime/pages/wakatime_page.dart';
import '../projects/pages/projects_page.dart';
import 'controller/shell_controller.dart';
import 'controller/shell_tab_enum.dart';

class ShellTabPage extends StatelessWidget {
  const ShellTabPage({
    super.key,
    required this.controller,
    required this.shownTab,
  });

  final ShellController controller;
  final ShellTabEnum shownTab;

  @override
  Widget build(BuildContext context) {
    return switch (shownTab) {
      ShellTabEnum.projects => ProjectsPage(
        controller: controller.projectsController,
      ),
      ShellTabEnum.wakatime => WakaTimePage(
        controller: controller.wakaTimeController,
      ),
      ShellTabEnum.agents => AgentsPage(
        controller: controller.agentsController,
      ),
    };
  }
}
