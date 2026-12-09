import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../version_detail/version_detail_route.dart';
import '../components/proposal_detail_failure_component.dart';
import '../components/proposal_detail_success_component.dart';
import '../controllers/proposal_detail_controller.dart';
import '../controllers/proposal_detail_store.dart';

class ProposalDetailPage extends StatefulWidget {
  const ProposalDetailPage({
    super.key,
    required this.controller,
  });

  final ProposalDetailController controller;

  @override
  State<ProposalDetailPage> createState() => _ProposalDetailPageState();
}

class _ProposalDetailPageState extends State<ProposalDetailPage> {
  ProposalDetailController get controller => widget.controller;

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
        title: Text(context.l10n.proposals),
        actions: [
          IconButton(
            tooltip: context.l10n.open_file,
            onPressed: controller.openDocument,
            icon: const Icon(Icons.open_in_new),
          ),
          IconButton(
            tooltip: context.l10n.refresh,
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            ProposalDetailStoreInitialState() => const Offstage(),
            ProposalDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProposalDetailStoreFailureState(:final failure) =>
              ProposalDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            ProposalDetailStoreSuccessState(:final detail) =>
              ProposalDetailSuccessComponent(
                detail: detail,
                selection: controller.store.selection,
                documentController: controller.store.documentController,
                loadedDocument: controller.store.loadedDocument,
                isEditing: controller.store.isEditing,
                isSaving: controller.store.isSaving,
                onRefineWithClaude: () => controller.refineWithClaude(
                  title: context.l10n.claude,
                ),
                onMarkReady: controller.markReady,
                onToggleEditing: controller.toggleEditing,
                onSave: controller.saveDocument,
                onDiscard: controller.discardEdits,
                onToggleProject: controller.toggleProject,
                onModeChanged: controller.setMode,
                onStartAgents: () => controller.startAgents(
                  title: context.l10n.claude,
                ),
                onOpenVersion: (hash) =>
                    context.pushRoute(VersionDetailRoute(hash: hash)),
                onAskClaudeToApply: () => controller.askClaudeToApplyToLayer(
                  title: context.l10n.claude,
                ),
              ),
          };
        },
      ),
    );
  }
}
