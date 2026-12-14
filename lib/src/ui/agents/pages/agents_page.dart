import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/agents_failure_component.dart';
import '../components/agents_success_component.dart';
import '../controllers/agents_controller.dart';
import '../controllers/agents_store.dart';
import '../controllers/agents_view_mode_enum.dart';

class AgentsPage extends StatefulWidget {
  const AgentsPage({
    super.key,
    required this.controller,
    required this.isVisible,
  });

  final AgentsController controller;
  final bool isVisible;

  @override
  State<AgentsPage> createState() => _AgentsPageState();
}

class _AgentsPageState extends State<AgentsPage> {
  AgentsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.agents),
        actions: [
          ListenableBuilder(
            listenable: controller.store,
            builder: (context, child) {
              return SegmentedButton<AgentsViewModeEnum>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: AgentsViewModeEnum.list,
                    icon: const Icon(Icons.view_list),
                    label: Text(context.l10n.list),
                  ),
                  ButtonSegment(
                    value: AgentsViewModeEnum.grid,
                    icon: const Icon(Icons.grid_view),
                    label: Text(context.l10n.grid),
                  ),
                ],
                selected: {controller.store.viewMode},
                onSelectionChanged: (selected) =>
                    controller.setViewMode(selected.single),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          controller.store,
          controller.terminalController.store,
        ]),
        builder: (context, child) {
          return switch (controller.store.state) {
            AgentsStoreInitialState() => const Offstage(),
            AgentsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            AgentsStoreFailureState(:final failure) => AgentsFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
            AgentsStoreSuccessState(:final overview) => AgentsSuccessComponent(
              overview: overview,
              viewMode: controller.store.viewMode,
              showLiveTerminals: widget.isVisible,
              terminalSessionOf: controller.terminalSessionOf,
              dockIdOf: controller.dockIdOf,
              isShownInPanel: controller.isShownInPanel,
              onOpen: controller.openInPanel,
            ),
          };
        },
      ),
    );
  }
}
