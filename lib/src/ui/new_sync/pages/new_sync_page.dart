import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_target_entity.dart';
import '../../sync_detail/sync_detail_route.dart';
import '../components/new_sync_failure_component.dart';
import '../components/new_sync_success_component.dart';
import '../controllers/new_sync_controller.dart';
import '../controllers/new_sync_store.dart';

class NewSyncPage extends StatefulWidget {
  const NewSyncPage({
    super.key,
    required this.controller,
  });

  final NewSyncController controller;

  @override
  State<NewSyncPage> createState() => _NewSyncPageState();
}

class _NewSyncPageState extends State<NewSyncPage> {
  NewSyncController get controller => widget.controller;

  NewSyncStore get store => controller.store;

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

  Future<void> onStart() async {
    await controller.start(title: context.l10n.sync);

    if (store.startedSyncId case final id? when mounted) {
      context.pushReplacementRoute(SyncDetailRoute(id: id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.new_sync),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          final state = store.state;
          final targets = state is NewSyncStoreSuccessState
              ? NewSyncController.targetsOf(
                  state.candidates,
                  selection: store.selection,
                  groupsAsOne: store.groupsAsOne,
                )
              : const <SyncTargetEntity>[];

          return switch (state) {
            NewSyncStoreInitialState() => const Offstage(),
            NewSyncStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            NewSyncStoreFailureState(:final failure) => NewSyncFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
            NewSyncStoreSuccessState(:final candidates) =>
              NewSyncSuccessComponent(
                candidates: candidates,
                targets: targets,
                minutesByTarget: [
                  for (final target in targets)
                    NewSyncController.estimateMinutes(
                      target,
                      candidates,
                      store.mode,
                    ),
                ],
                mode: store.mode,
                selection: store.selection,
                groupsAsOne: store.groupsAsOne,
                isStarting: store.isStarting,
                plan: store.plan,
                expandedAgents: store.expandedAgents,
                isProcedureExpanded: store.isProcedureExpanded,
                onModeChanged: controller.setMode,
                onToggleGroup: controller.toggleGroup,
                onToggleProject: controller.toggleProject,
                onToggleGroupAsOne: controller.toggleGroupAsOne,
                onStart: onStart,
                onToggleAgent: controller.toggleAgentExpanded,
                onToggleProcedure: controller.toggleProcedureExpanded,
                onOpenFile: controller.openFile,
              ),
          };
        },
      ),
    );
  }
}
