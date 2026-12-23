import 'dart:async';

import 'package:feature_git/feature_git.dart';
import '../../git/app_git_dialogs_extension.dart';
import '../../git_remotes/components/git_remotes_dialog.dart';
import '../components/project_git_menu_widget.dart';
import '../controllers/project_git_controller.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../shell/controller/shell_tab_enum.dart';
import '../../shell/shell_route.dart';
import '../components/project_detail_failure_component.dart';
import '../components/project_detail_success_component.dart';
import '../components/lock_button_widget.dart';
import '../components/open_in_agents_button_widget.dart';
import '../components/project_overview_component.dart';
import '../components/project_tools_component.dart';
import '../components/project_section_bar.dart';
import '../components/remove_project_dialog.dart';
import '../components/run_button_widget.dart';
import '../controllers/project_detail_controller.dart';
import '../controllers/project_detail_store.dart';
import '../controllers/project_section_enum.dart';
import '../controllers/project_activity_controller.dart';
import 'project_activity_page.dart';

class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({
    super.key,
    required this.controller,
    required this.workspaceController,
    required this.gitController,
  });

  final ProjectDetailController controller;
  final ProjectActivityController workspaceController;
  final ProjectGitController gitController;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  ProjectDetailController get controller => widget.controller;

  ProjectDetailStore get store => controller.store;

  ProjectActivityController get workspaceController =>
      widget.workspaceController;

  ProjectGitController get git => widget.gitController;

  /// The project's repository once it is loaded.
  GitRepositoryEntity? get repository => switch (store.state) {
    ProjectDetailStoreSuccessState(:final detail) => GitRepositoryEntity(
      name: detail.project.name,
      path: detail.project.path,
    ),
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    store.addListener(onStoreChanged);
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  @override
  void dispose() {
    store.removeListener(onStoreChanged);
    controller.stopWatchingChanges();
    workspaceController.stopWatching();
    super.dispose();
  }

  Future<void> init() async {
    controller.startWatchingChanges();
    workspaceController.init();
    await controller.init();
  }

  void onStoreChanged() {
    if (store.state is! ProjectDetailStoreEmptyState || !mounted) {
      return;
    }

    if (context.maybePop() == false) {
      context.goToRoute(ShellRoute(tab: ShellTabEnum.projects));
    }
  }

  Future<void> onRemove() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return RemoveProjectDialog(
          projectName: controller.name ?? '',
        );
      },
    );

    if (isConfirmed ?? false) {
      await controller.removeProject();
    }
  }

  Future<void> onFetch() async {
    final repository = this.repository;

    if (repository == null) {
      return;
    }

    final output = await git.fetch(repository);

    if (output != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.could_not_fetch_x_y(repository.name, output),
          ),
        ),
      );
    }

    await controller.refresh();
  }

  Future<void> onReviewAndCommit() async {
    final repository = this.repository;

    if (repository == null) {
      return;
    }

    unawaited(git.startCommitReview(repository));
    await context.showAppCommitReview(git.commitReviewController);
    await controller.refresh();
  }

  Future<void> onCommitAll() async {
    final repository = this.repository;

    if (repository == null) {
      return;
    }

    git.startQuickCommit(repository);
    await context.showAppQuickCommit(git.quickCommitController);
    await controller.refresh();
  }

  Future<void> onAgentCommits() async {
    final repository = this.repository;

    if (repository != null) {
      await git.commitWithAgent(repository, title: context.l10n.commit);
    }
  }

  Future<void> onPush() async {
    final repository = this.repository;

    if (repository == null) {
      return;
    }

    unawaited(git.startPushReview(repository));
    await context.showAppPushReview(git.pushReviewController);
    await controller.refresh();
  }

  Future<void> onOpenRemotes() async {
    final repository = this.repository;

    if (repository == null) {
      return;
    }

    final gitRemotes = git.gitRemotesController;

    unawaited(git.openRemotes(repository));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return GitRemotesDialog(
          store: gitRemotes.store,
          onEdit: gitRemotes.startEditing,
          onRemove: gitRemotes.remove,
          onSubmit: gitRemotes.submit,
          onCancelEditing: gitRemotes.cancelEditing,
        );
      },
    );
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;
        final project = switch (state) {
          ProjectDetailStoreSuccessState(:final detail) => detail.project,
          _ => null,
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(controller.name ?? context.l10n.projects),
            actions: [
              if (project != null)
                OpenInAgentsButtonWidget(
                  isOpen: store.isOpenInAgents,
                  onToggle: controller.toggleOpenInAgents,
                ),
              if (project != null)
                RunButtonWidget(
                  projectDevice: project.runDevice,
                  defaultDevice: store.defaultDevice,
                  devices: store.devices,
                  onRun: () => controller.run(title: context.l10n.run),
                  onOpenDevices: controller.loadDevices,
                  onDeviceSelected: controller.setRunDevice,
                ),
              if (project != null)
                ProjectGitMenuWidget(
                  onFetch: onFetch,
                  onReviewAndCommit: onReviewAndCommit,
                  onCommitAll: onCommitAll,
                  onAgentCommits: onAgentCommits,
                  onPush: onPush,
                  onOpenRemotes: onOpenRemotes,
                ),
              ProjectToolsComponent(
                onOpenChat: () => controller.openChat(
                  title: context.l10n.chat_with_the_agent,
                ),
                onOpenClaude: () =>
                    controller.openAgentTerminal(title: context.l10n.agent),
                onOpenTerminal: () =>
                    controller.openTerminal(title: context.l10n.shell),
                onOpenInFiles: controller.openInFiles,
                onOpenInAndroidStudio: controller.openInAndroidStudio,
                onOpenInTerminalApp: controller.openInTerminalApp,
                onRemove: onRemove,
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: ProjectSectionBar(
                section: store.section,
                onSelected: controller.selectSection,
              ),
            ),
          ),
          body:
              store.section == ProjectSectionEnum.overview &&
                  state is! ProjectDetailStoreEmptyState
              ? ProjectOverviewComponent(
                  detail: switch (state) {
                    ProjectDetailStoreSuccessState(:final detail) => detail,
                    _ => null,
                  },
                  headerTrailing: LockButtonWidget(
                    isLocked: store.isLocked,
                    onToggle: controller.toggleLocked,
                  ),
                  activity: ProjectActivityPage(
                    controller: workspaceController,
                  ),
                )
              : switch (state) {
                  ProjectDetailStoreInitialState() ||
                  ProjectDetailStoreEmptyState() => const Offstage(),
                  ProjectDetailStoreLoadingState() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  ProjectDetailStoreFailureState(:final failure) =>
                    ProjectDetailFailureComponent(
                      failure: failure,
                      onRetry: controller.retry,
                    ),
                  ProjectDetailStoreSuccessState(:final detail) =>
                    ProjectDetailSuccessComponent(
                      detail: detail,
                      onOpenFile: controller.openFile,
                      onSetParent: controller.setParent,
                      expandedPaths: store.expandedPaths,
                      onTogglePath: controller.togglePath,
                      onRequestPreview: () => controller.requestPreview(
                        title: context.l10n.preview_update,
                      ),
                      onApplyPreview: controller.applyPreview,
                      onDiscardPreview: controller.discardPreview,
                    ),
                },
        );
      },
    );
  }
}
