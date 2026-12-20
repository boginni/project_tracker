import 'package:flutter/material.dart';
import '../agents/pages/agents_page.dart';
import '../workspaces/pages/workspaces_page.dart';
import '../features/pages/features_page.dart';
import '../harness/pages/harness_page.dart';
import '../proposals/pages/proposals_page.dart';
import '../versions/pages/versions_page.dart';
import '../projects/pages/projects_page.dart';
import '../principles/pages/principles_page.dart';
import '../syncs/pages/syncs_page.dart';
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
      ShellTabEnum.workspaces => WorkspacesPage(
        controller: controller.workspacesController,
      ),
      ShellTabEnum.harness => HarnessPage(
        controller: controller.harnessController,
      ),
      ShellTabEnum.features => FeaturesPage(
        controller: controller.featuresController,
      ),
      ShellTabEnum.principles => PrinciplesPage(
        controller: controller.principlesController,
      ),
      ShellTabEnum.proposals => ProposalsPage(
        controller: controller.proposalsController,
      ),
      ShellTabEnum.syncs => SyncsPage(
        controller: controller.syncsController,
      ),
      ShellTabEnum.versions => VersionsPage(
        controller: controller.versionsController,
      ),
      ShellTabEnum.agents => AgentsPage(
        controller: controller.agentsController,
      ),
    };
  }
}
