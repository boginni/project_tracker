import 'package:app_l10n/app_l10n.dart';
import '../components/secrets_list_dialog.dart';
import 'package:flutter/material.dart';

import '../components/commits_dialog.dart';
import '../components/project_activity_failure_component.dart';
import '../components/project_activity_success_component.dart';
import '../components/uncommitted_work_dialog.dart';
import '../controllers/project_activity_controller.dart';
import '../controllers/project_activity_store.dart';
import '../../../domain/dto/entities/project_activity_entity.dart';

class ProjectActivityPage extends StatelessWidget {
  const ProjectActivityPage({super.key, required this.controller});

  final ProjectActivityController controller;

  Future<void> onShowUncommitted(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return UncommittedWorkDialog(
          store: controller.store,
          onTogglePath: controller.togglePath,
          onToggleFolder: controller.toggleFolder,
          onToggleShowsFolders: controller.toggleShowsFolders,
        );
      },
    );
  }

  Future<void> onShowLocalCommits(
    BuildContext context,
    ProjectActivityEntity workspace,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return CommitsDialog(
          title: context.l10n.local_commits,
          commits: workspace.localCommits,
          commitCount: workspace.localCommitCount,
        );
      },
    );
  }

  Future<void> onShowRemoteCommits(
    BuildContext context,
    ProjectActivityEntity workspace,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return CommitsDialog(
          title: context.l10n.remote_commits,
          commits: workspace.remoteCommits,
          commitCount: workspace.remoteCommitCount,
        );
      },
    );
  }

  Future<void> onShowSecrets(
    BuildContext context,
    ProjectActivityEntity workspace,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return SecretsListDialog(paths: workspace.secretPaths);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = controller.store;

    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, state, child) {
        return switch (state) {
          ProjectActivityStoreInitialState() => const Offstage(),
          ProjectActivityStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          ProjectActivityStoreFailureState(:final failure) =>
            ProjectActivityFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
          ProjectActivityStoreSuccessState(:final workspace) =>
            ProjectActivitySuccessComponent(
              workspace: workspace,
              showsAgentRuns: store.showsAgentRuns,
              sessionsInApp: controller.sessionsShownInApp(
                workspace.sessions,
              ),
              onShowUncommitted: () => onShowUncommitted(context),
              onShowLocalCommits: () => onShowLocalCommits(context, workspace),
              onShowRemoteCommits: () =>
                  onShowRemoteCommits(context, workspace),
              onShowSecrets: () => onShowSecrets(context, workspace),
              onToggleShowsAgentRuns: controller.toggleShowsAgentRuns,
              onShowSession: controller.showSession,
              onResumeSession: controller.resumeSession,
            ),
        };
      },
    );
  }
}
