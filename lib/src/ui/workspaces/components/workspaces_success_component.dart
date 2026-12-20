import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import 'workspace_tile.dart';

class WorkspacesSuccessComponent extends StatelessWidget {
  const WorkspacesSuccessComponent({
    super.key,
    required this.workspaces,
    required this.onOpen,
  });

  final List<WorkspaceEntity> workspaces;
  final ValueSetter<WorkspaceEntity> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: workspaces.length,
      itemBuilder: (context, index) {
        final workspace = workspaces[index];

        return WorkspaceTile(
          workspace: workspace,
          onTap: () => onOpen(workspace),
        );
      },
    );
  }
}
