import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../project_detail/project_detail_route.dart';
import '../../version_detail/version_detail_route.dart';
import '../components/sync_detail_failure_component.dart';
import '../components/sync_detail_success_component.dart';
import '../controllers/sync_detail_controller.dart';
import '../controllers/sync_detail_store.dart';

class SyncDetailPage extends StatefulWidget {
  const SyncDetailPage({
    super.key,
    required this.controller,
  });

  final SyncDetailController controller;

  @override
  State<SyncDetailPage> createState() => _SyncDetailPageState();
}

class _SyncDetailPageState extends State<SyncDetailPage> {
  SyncDetailController get controller => widget.controller;

  SyncDetailStore get store => controller.store;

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
    controller.stopWatchingChanges();
    super.dispose();
  }

  Future<void> init() async {
    controller.startWatchingChanges();
    await controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.sync),
        actions: [
          IconButton(
            tooltip: context.l10n.refresh,
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.state) {
            SyncDetailStoreInitialState() => const Offstage(),
            SyncDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            SyncDetailStoreFailureState(:final failure) =>
              SyncDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            SyncDetailStoreSuccessState(:final detail) =>
              SyncDetailSuccessComponent(
                detail: detail,
                expandedProjects: store.expandedProjects,
                refactorSelection: store.refactorSelection,
                onToggleExpanded: controller.toggleExpanded,
                onToggleRefactor: controller.toggleRefactor,
                onToggleAllRefactors: controller.toggleAllRefactors,
                onStartRefactors: () => controller.startRefactors(
                  title: context.l10n.refactor,
                ),
                onOpenProject: (name) =>
                    context.pushRoute(ProjectDetailRoute(name: name)),
                onOpenVersion: (hash) =>
                    context.pushRoute(VersionDetailRoute(hash: hash)),
                expandedAgents: store.expandedAgents,
                isProcedureExpanded: store.isProcedureExpanded,
                onToggleAgent: controller.toggleAgentExpanded,
                onToggleProcedure: controller.toggleProcedureExpanded,
                onOpenFile: controller.openFile,
                claudeMdDiffControllers: store.claudeMdDiffControllers,
                onApplyClaudeMd: controller.applyClaudeMd,
                onDiscardClaudeMd: controller.discardClaudeMd,
              ),
          };
        },
      ),
    );
  }
}
