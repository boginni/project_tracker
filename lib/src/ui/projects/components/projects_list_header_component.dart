import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ProjectsListHeaderComponent extends StatelessWidget {
  const ProjectsListHeaderComponent({
    super.key,
    required this.deviceMenu,
    required this.showsOnlyOpenSessions,
    required this.onToggleOpenSessions,
    required this.onOpenAccountProjects,
    required this.onAddProject,
    required this.onNewProject,
  });

  final Widget deviceMenu;
  final bool showsOnlyOpenSessions;
  final VoidCallback onToggleOpenSessions;
  final VoidCallback onOpenAccountProjects;
  final VoidCallback onAddProject;
  final VoidCallback onNewProject;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        spacing: 4,
        children: [
          Expanded(
            child: Text(
              context.l10n.projects,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          IconButton(
            tooltip: showsOnlyOpenSessions
                ? context.l10n.show_all_projects
                : context.l10n.show_only_projects_with_open_session,
            isSelected: showsOnlyOpenSessions,
            onPressed: onToggleOpenSessions,
            icon: const Icon(Icons.smart_toy_outlined),
            selectedIcon: const Icon(Icons.smart_toy),
          ),
          deviceMenu,
          IconButton(
            tooltip: context.l10n.account_projects,
            onPressed: onOpenAccountProjects,
            icon: const Icon(Icons.cloud_sync_outlined),
          ),
          IconButton(
            tooltip: context.l10n.add_existing_project,
            onPressed: onAddProject,
            icon: const Icon(Icons.create_new_folder_outlined),
          ),
          IconButton.filledTonal(
            tooltip: context.l10n.new_project,
            onPressed: onNewProject,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
