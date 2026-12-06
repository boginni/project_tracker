import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_rule_status_entity.dart';
import '../../rule_detail/rule_detail_route.dart';
import '../../shell/shell_routes.dart';
import '../components/project_detail_failure_component.dart';
import '../components/project_detail_success_component.dart';
import '../components/remove_project_dialog.dart';
import '../controllers/project_detail_controller.dart';
import '../controllers/project_detail_store.dart';

class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({
    super.key,
    required this.controller,
  });

  final ProjectDetailController controller;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  ProjectDetailController get controller => widget.controller;

  ProjectDetailStore get store => controller.store;

  StreamSubscription<Result<void>>? changesSubscription;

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
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }

  Future<void> init() async {
    changesSubscription = controller.watchChanges().listen(onChanges);
    await controller.init();
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(controller.refresh());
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
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.projects),
        actions: [
          IconButton(
            tooltip: context.l10n.ask_claude_here,
            onPressed: () => controller.openClaude(
              title: context.l10n.claude,
            ),
            icon: const Icon(Icons.auto_awesome),
          ),
          IconButton(
            tooltip: context.l10n.open_terminal_here,
            onPressed: () => controller.openTerminal(title: context.l10n.shell),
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
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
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
              ),
          };
        },
      ),
    );
  }
}
