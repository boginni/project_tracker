import 'package:flutter/material.dart';
import '../components/project_workspace_failure_component.dart';
import '../components/project_workspace_success_component.dart';
import '../controllers/project_workspace_controller.dart';
import '../controllers/project_workspace_store.dart';

class ProjectWorkspacePage extends StatelessWidget {
  const ProjectWorkspacePage({super.key, required this.controller});

  final ProjectWorkspaceController controller;

  @override
  Widget build(BuildContext context) {
    final store = controller.store;

    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, state, child) {
        return switch (state) {
          ProjectWorkspaceStoreInitialState() => const Offstage(),
          ProjectWorkspaceStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          ProjectWorkspaceStoreFailureState(:final failure) =>
            ProjectWorkspaceFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
          ProjectWorkspaceStoreSuccessState(:final workspace) =>
            ProjectWorkspaceSuccessComponent(
              workspace: workspace,
              expandedPaths: store.expandedPaths,
              collapsedFolders: store.collapsedFolders,
              showsFolders: store.showsFolders,
              showsAgentRuns: store.showsAgentRuns,
              sessionsInApp: controller.sessionsShownInApp(
                workspace.sessions,
              ),
              onTogglePath: controller.togglePath,
              onToggleFolder: controller.toggleFolder,
              onToggleShowsFolders: controller.toggleShowsFolders,
              onToggleShowsAgentRuns: controller.toggleShowsAgentRuns,
              onShowSession: controller.showSession,
              onResumeSession: controller.resumeSession,
            ),
        };
      },
    );
  }
}
