import 'dart:async';

import '../../secrets/components/secrets_dialog.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import '../../account_projects/components/account_projects_dialog.dart';
import '../../auth/routes/sign_in_route.dart';
import '../../git/app_git_dialogs_extension.dart';
import '../../git/app_git_texts.dart';
import '../components/add_project_dialog.dart';
import '../components/default_device_menu_widget.dart';
import '../components/new_project_dialog.dart';
import '../components/projects_empty_component.dart';
import '../components/projects_failure_component.dart';
import '../components/projects_list_header_component.dart';
import '../components/projects_success_component.dart';
import '../controllers/projects_controller.dart';
import '../controllers/projects_store.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.controller,
  });

  final ProjectsController controller;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  ProjectsController get controller => widget.controller;

  ProjectsStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  @override
  void dispose() {
    controller.stopPolling();
    super.dispose();
  }

  Future<void> init() async {
    await controller.init();
  }

  Future<void> onAddProject() async {
    controller.creationController.startAddingProject();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AddProjectDialog(
          store: controller.creationController.addProjectStore,
          onSubmit: controller.creationController.addProject,
          onBrowse: controller.creationController.pickProjectFolder,
        );
      },
    );
    await controller.refresh();
  }

  Future<void> onOpenAccountProjects() async {
    final accountProjects = controller.accountProjectsController;

    unawaited(accountProjects.init());

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AccountProjectsDialog(
          store: accountProjects.store,
          onToggle: accountProjects.toggle,
          onToggleAll: accountProjects.toggleAll,
          onSave: accountProjects.saveLocalProjects,
          onAdd: accountProjects.addSelected,
          onClone: accountProjects.cloneSelected,
          onSignIn: () {
            Navigator.of(dialogContext).pop();
            context.pushRoute(SignInRoute());
          },
          onRetry: accountProjects.init,
        );
      },
    );
    await controller.refresh();
  }

  void onSignInToClone() {
    controller.dismissClone();
    context.pushRoute(SignInRoute());
  }

  Future<void> onNewProject() async {
    unawaited(controller.creationController.startCreatingProject());

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return NewProjectDialog(
          store: controller.creationController.newProjectStore,
          onParentChanged: controller.creationController.selectParent,
          onSubmit: controller.creationController.createProject,
        );
      },
    );

    if (name != null && mounted) {
      controller.selectProject(name);
      await controller.refresh();
    }
  }

  void onTapProject(ProjectOverviewEntity overview) {
    controller.selectProject(overview.project.name);
  }

  Future<void> onReviewCommits() async {
    unawaited(controller.startCommitReview());
    await context.showAppCommitReview(controller.commitReviewController);
    await controller.refresh();
  }

  Future<void> onCommitWithOneMessage() async {
    controller.startQuickCommit();
    await context.showAppQuickCommit(controller.quickCommitController);
    await controller.refresh();
  }

  Future<void> onCommitWithClaude() async {
    await controller.commitSelectedWithClaude(title: context.l10n.commit);
  }

  Future<void> onSecrets() async {
    unawaited(controller.openSecretsOfSelected());
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return SecretsDialog(controller: controller.secretsController);
      },
    );
  }

  Future<void> onCommitAndPush() async {
    controller.startQuickCommit();
    await context.showAppQuickCommit(controller.quickCommitController);
    await controller.refresh();

    if (mounted == false ||
        controller.quickCommitController.store.results == null) {
      return;
    }

    await onPush();
  }

  Future<void> onPush() async {
    unawaited(controller.startPushReview());
    await context.showAppPushReview(controller.pushReviewController);
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          final header = ProjectsListHeaderComponent(
            deviceMenu: DefaultDeviceMenuWidget(
              defaultDevice: store.defaultDevice,
              devices: store.devices,
              onOpen: controller.loadDevices,
              onSelected: controller.setDefaultDevice,
            ),
            showsOnlyOpenSessions: store.showsOnlyOpenSessions,
            onToggleOpenSessions: controller.toggleOpenSessionsFilter,
            onOpenAccountProjects: onOpenAccountProjects,
            onAddProject: onAddProject,
            onNewProject: onNewProject,
          );

          return switch (state) {
            ProjectsStoreInitialState() => const Offstage(),
            ProjectsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProjectsStoreFailureState(:final failure) =>
              ProjectsFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            ProjectsStoreEmptyState() => ProjectsEmptyComponent(header: header),
            ProjectsStoreSuccessState(:final projects) =>
              ProjectsSuccessComponent(
                header: header,
                projects: projects,
                showsOnlyOpenSessions: store.showsOnlyOpenSessions,
                currentProject: store.currentProject,
                currentGroup: store.currentGroup,
                currentDetailKey: store.currentDetailKey,
                currentDetail: store.detailRoutes[store.currentDetailKey],
                collapsedSections: store.collapsedSections,
                onToggleSection: controller.toggleSection,
                selection: store.selection,
                isBusy: store.isBusy,
                gitResults: store.gitResults,
                cloneProgress: store.cloneProgress,
                cloneFailure: store.cloneFailure,
                gitTexts: getAppGitTexts(context),
                onTap: onTapProject,
                onToggleSelected: controller.toggleSelection,
                onToggleGroup: controller.toggleGroupSelection,
                onOpenGroup: controller.selectGroup,
                onClearSelection: controller.clearSelection,
                onFetch: controller.fetchSelected,
                onClone: () => controller.cloneSelected(
                  noRemoteMessage: context.l10n.no_remote_saved_in_the_account,
                ),
                onReviewCommits: onReviewCommits,
                onCommitWithOneMessage: onCommitWithOneMessage,
                onCommitWithClaude: onCommitWithClaude,
                onPush: onPush,
                onSecrets: onSecrets,
                onCommitAndPush: onCommitAndPush,
                onRun: () => controller.runSelected(title: context.l10n.run),
                onOpenInAgents: controller.openSelectedInAgents,
                onBroadcast: controller.broadcastToSelected,
                lockedNames: controller.store.lockedNames,
                onDismissResults: controller.dismissGitResults,
                onSignIn: onSignInToClone,
                onDismissClone: controller.dismissClone,
              ),
          };
        },
      ),
    );
  }
}
