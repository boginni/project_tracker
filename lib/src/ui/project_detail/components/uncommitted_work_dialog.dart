import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/project_activity_store.dart';
import 'working_tree_component.dart';

class UncommittedWorkDialog extends StatelessWidget {
  const UncommittedWorkDialog({
    super.key,
    required this.store,
    required this.onTogglePath,
    required this.onToggleFolder,
    required this.onToggleShowsFolders,
  });

  final ProjectActivityStore store;
  final ValueSetter<String> onTogglePath;
  final ValueSetter<String> onToggleFolder;
  final VoidCallback onToggleShowsFolders;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: 900,
        height: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListenableBuilder(
                listenable: store,
                builder: (context, child) {
                  return switch (store.state) {
                    ProjectActivityStoreSuccessState(:final workspace) =>
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(8),
                        child: WorkingTreeComponent(
                          workingTree: workspace.workingTree,
                          diffs: workspace.diffs,
                          expandedPaths: store.expandedPaths,
                          collapsedFolders: store.collapsedFolders,
                          showsFolders: store.showsFolders,
                          onToggle: onTogglePath,
                          onToggleFolder: onToggleFolder,
                          onToggleShowsFolders: onToggleShowsFolders,
                        ),
                      ),
                    _ => const SizedBox.shrink(),
                  };
                },
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.close),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
