import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../../workspace_board/workspace_board_route.dart';
import '../components/workspaces_empty_component.dart';
import '../components/workspaces_failure_component.dart';
import '../components/workspaces_success_component.dart';
import '../controllers/workspaces_controller.dart';
import '../controllers/workspaces_store.dart';

class WorkspacesPage extends StatefulWidget {
  const WorkspacesPage({
    super.key,
    required this.controller,
  });

  final WorkspacesController controller;

  @override
  State<WorkspacesPage> createState() => _WorkspacesPageState();
}

class _WorkspacesPageState extends State<WorkspacesPage> {
  WorkspacesController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> onOpen(WorkspaceEntity workspace) async {
    await context.pushRoute(WorkspaceBoardRoute(id: workspace.id));
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.workspaces)),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            WorkspacesStoreInitialState() => const Offstage(),
            WorkspacesStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspacesStoreFailureState(:final failure) =>
              WorkspacesFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            WorkspacesStoreEmptyState() => const WorkspacesEmptyComponent(),
            WorkspacesStoreSuccessState(:final workspaces) =>
              WorkspacesSuccessComponent(
                workspaces: workspaces,
                onOpen: onOpen,
              ),
          };
        },
      ),
    );
  }
}
