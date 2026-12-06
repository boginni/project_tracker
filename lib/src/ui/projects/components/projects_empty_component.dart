import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ProjectsEmptyComponent extends StatelessWidget {
  const ProjectsEmptyComponent({
    super.key,
    required this.onAddProject,
  });

  final VoidCallback onAddProject;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(
            context.l10n.no_tracked_projects,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(context.l10n.add_project_folder_to_monitor_harness),
          FilledButton.icon(
            onPressed: onAddProject,
            icon: const Icon(Icons.add),
            label: Text(context.l10n.add_project),
          ),
        ],
      ),
    );
  }
}
