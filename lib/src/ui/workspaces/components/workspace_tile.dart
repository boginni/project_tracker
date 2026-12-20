import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspaceTile extends StatelessWidget {
  const WorkspaceTile({
    super.key,
    required this.workspace,
    required this.onTap,
  });

  final WorkspaceEntity workspace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.view_kanban_outlined),
        title: Text(workspace.name),
        subtitle: Text(
          context.l10n.x_projects_y(
            workspace.projects.length,
            workspace.projects.map((project) => project.name).join(', '),
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
