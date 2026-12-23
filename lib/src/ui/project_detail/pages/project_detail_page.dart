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
  });

  final ProjectDetailController controller;
  final ProjectActivityController workspaceController;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  ProjectDetailController get controller => widget.controller;

  ProjectDetailStore get store => controller.store;

  ProjectActivityController get workspaceController =>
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
