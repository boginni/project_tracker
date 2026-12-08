import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_rule_status_entity.dart';
import '../../rule_detail/rule_detail_route.dart';
import '../../shell/shell_routes.dart';
import '../components/project_detail_failure_component.dart';
import '../components/project_detail_success_component.dart';
import '../components/project_workspace_failure_component.dart';
import '../components/project_workspace_success_component.dart';
import '../components/remove_project_dialog.dart';
import '../components/run_button_widget.dart';
import '../controllers/project_detail_controller.dart';
import '../controllers/project_detail_store.dart';
import '../controllers/project_section_enum.dart';
import '../controllers/project_workspace_controller.dart';
import '../controllers/project_workspace_store.dart';

class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({
    super.key,
    required this.controller,
    required this.workspaceController,
  });

  final ProjectDetailController controller;
  final ProjectWorkspaceController workspaceController;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  ProjectDetailController get controller => widget.controller;

  ProjectDetailStore get store => controller.store;

  ProjectWorkspaceController get workspaceController =>
      widget.workspaceController;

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
    if (store.state is! ProjectDetailStoreRemovedState || !mounted) {
      return;
    }

    if (!context.maybePop()) {
      context.goToRoute(ShellRoute());
    }
  }

  Future<void> onRemove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => RemoveProjectDialog(
        projectName: controller.name ?? '',
      ),
    );

    if (confirmed ?? false) {
      await controller.removeProject();
    }
  }

  Future<void> onTapRule(ProjectRuleStatusEntity status) async {
    await context.pushRoute(RuleDetailRoute(id: status.rule.id));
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
                RunButtonWidget(
                  projectDevice: project.runDevice,
                  defaultDevice: store.defaultDevice,
                  devices: store.devices,
                  onRun: () => controller.run(title: context.l10n.run),
                  onOpenDevices: controller.loadDevices,
                  onDeviceSelected: controller.setRunDevice,
                ),
              IconButton(
                tooltip: context.l10n.chat_with_claude,
                onPressed: () => controller.openChat(
                  title: context.l10n.chat_with_claude,
                ),
                icon: const Icon(Icons.forum_outlined),
              ),
              IconButton(
                tooltip: context.l10n.ask_claude_here,
                onPressed: () => controller.openClaude(
                  title: context.l10n.claude,
                ),
                icon: const Icon(Icons.auto_awesome),
              ),
              IconButton(
                tooltip: context.l10n.open_terminal_here,
                onPressed: () =>
                    controller.openTerminal(title: context.l10n.shell),
                icon: const Icon(Icons.terminal),
              ),
              IconButton(
                tooltip: context.l10n.open_in_android_studio,
                onPressed: controller.openInAndroidStudio,
                icon: const Icon(Icons.android),
              ),
              IconButton(
                tooltip: context.l10n.remove_project,
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SegmentedButton<ProjectSectionEnum>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ProjectSectionEnum.overview,
                      icon: const Icon(Icons.dashboard_outlined),
                      label: Text(context.l10n.overview),
                    ),
                    ButtonSegment(
                      value: ProjectSectionEnum.harness,
                      icon: const Icon(Icons.rule),
                      label: Text(context.l10n.harness),
                    ),
                  ],
                  selected: {store.section},
                  onSelectionChanged: (selected) =>
                      controller.selectSection(selected.single),
                ),
              ),
            ),
          ),
          body:
              store.section == ProjectSectionEnum.overview &&
                  state is! ProjectDetailStoreRemovedState
              ? buildWorkspace()
              : switch (state) {
                  ProjectDetailStoreInitialState() ||
                  ProjectDetailStoreRemovedState() => const Offstage(),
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
                      onTapRule: onTapRule,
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

  Widget buildWorkspace() {
    final workspaceStore = workspaceController.store;

    return ValueListenableBuilder(
      valueListenable: workspaceStore,
      builder: (context, state, child) {
        return switch (state) {
          ProjectWorkspaceStoreInitialState() => const Offstage(),
          ProjectWorkspaceStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          ProjectWorkspaceStoreFailureState(:final failure) =>
            ProjectWorkspaceFailureComponent(
              failure: failure,
              onRetry: workspaceController.retry,
            ),
          ProjectWorkspaceStoreSuccessState(:final workspace) =>
            ProjectWorkspaceSuccessComponent(
              workspace: workspace,
              expandedPaths: workspaceStore.expandedPaths,
              collapsedFolders: workspaceStore.collapsedFolders,
              showsFolders: workspaceStore.showsFolders,
              sessionsInApp: workspaceController.sessionsShownInApp(
                workspace.sessions,
              ),
              onTogglePath: workspaceController.togglePath,
              onToggleFolder: workspaceController.toggleFolder,
              onToggleShowsFolders: workspaceController.toggleShowsFolders,
              onShowSession: workspaceController.showSession,
              onResumeSession: workspaceController.resumeSession,
            ),
        };
      },
    );
  }
}
