import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tracked_project_entity.dart';
import '../../project_detail/project_detail_route.dart';
import '../components/harness_failure_component.dart';
import '../components/harness_success_component.dart';
import '../components/new_group_dialog.dart';
import '../components/new_setup_dialog.dart';
import '../controllers/harness_controller.dart';
import '../controllers/harness_store.dart';

class HarnessPage extends StatefulWidget {
  const HarnessPage({
    super.key,
    required this.controller,
  });

  final HarnessController controller;

  @override
  State<HarnessPage> createState() => _HarnessPageState();
}

class _HarnessPageState extends State<HarnessPage> {
  HarnessController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  Future<void> init() async {
    await controller.init();
  }

  Future<void> onNewSetup() async {
    controller.startSetupForm();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return NewSetupDialog(
          store: controller.formStore,
          onSubmit: controller.createSetup,
        );
      },
    );
  }

  Future<void> onNewGroup() async {
    final state = controller.store.state;

    if (state is! HarnessStoreSuccessState) {
      return;
    }

    controller.startGroupForm();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return NewGroupDialog(
          store: controller.formStore,
          setups: [for (final node in state.tree.setups) node.setup],
          onSetupChanged: controller.selectSetup,
          onSubmit: controller.createGroup,
        );
      },
    );
  }

  Future<void> onTapProject(TrackedProjectEntity project) async {
    await context.pushRoute(ProjectDetailRoute(name: project.name));
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.harness),
        actions: [
          TextButton.icon(
            onPressed: onNewGroup,
            icon: const Icon(Icons.workspaces_outline),
            label: Text(context.l10n.new_group),
          ),
          TextButton.icon(
            onPressed: onNewSetup,
            icon: const Icon(Icons.account_tree_outlined),
            label: Text(context.l10n.new_setup),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            HarnessStoreInitialState() => const Offstage(),
            HarnessStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            HarnessStoreFailureState(:final failure) => HarnessFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
            HarnessStoreSuccessState(:final tree) => HarnessSuccessComponent(
              tree: tree,
              onOpenFile: controller.openFile,
              onOpenInAndroidStudio: controller.openInAndroidStudio,
              onAskClaudeInSetup: (node) => controller.askClaudeInSetup(
                node,
                title: context.l10n.claude,
              ),
              onAskClaudeWithGroup: (node) => controller.askClaudeWithGroup(
                node,
                title: context.l10n.claude,
              ),
              onTapProject: onTapProject,
            ),
          };
        },
      ),
    );
  }
}
