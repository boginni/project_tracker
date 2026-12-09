import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../principle_detail/principle_detail_route.dart';
import '../components/alignment_detail_failure_component.dart';
import '../components/alignment_detail_success_component.dart';
import '../controllers/alignment_detail_controller.dart';
import '../controllers/alignment_detail_store.dart';

class AlignmentDetailPage extends StatefulWidget {
  const AlignmentDetailPage({
    super.key,
    required this.controller,
  });

  final AlignmentDetailController controller;

  @override
  State<AlignmentDetailPage> createState() => _AlignmentDetailPageState();
}

class _AlignmentDetailPageState extends State<AlignmentDetailPage> {
  AlignmentDetailController get controller => widget.controller;

  AlignmentDetailStore get store => controller.store;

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
        title: Text(context.l10n.alignment_check),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.state) {
            AlignmentDetailStoreInitialState() => const Offstage(),
            AlignmentDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            AlignmentDetailStoreFailureState(:final failure) =>
              AlignmentDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            AlignmentDetailStoreSuccessState(:final detail) =>
              AlignmentDetailSuccessComponent(
                detail: detail,
                expandedPrinciples: store.expandedPrinciples,
                isAgentExpanded: store.isAgentExpanded,
                isProcedureExpanded: store.isProcedureExpanded,
                onTogglePrinciple: controller.togglePrinciple,
                onToggleAgent: controller.toggleAgent,
                onToggleProcedure: controller.toggleProcedure,
                onOpenPrinciple: (id) =>
                    context.pushRoute(PrincipleDetailRoute(id: id)),
              ),
          };
        },
      ),
    );
  }
}
