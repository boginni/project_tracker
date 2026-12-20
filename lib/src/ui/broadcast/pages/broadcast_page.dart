import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/broadcast_controller.dart';
import '../controllers/broadcast_store.dart';
import '../components/broadcast_empty_component.dart';
import '../components/broadcast_failure_component.dart';
import '../components/broadcast_success_component.dart';

/// Shown in the dock's agents section instead of the cards while open.
class BroadcastPage extends StatelessWidget {
  const BroadcastPage({super.key, required this.controller});

  final BroadcastController controller;

  BroadcastStore get store => controller.store;

  Future<void> onSend(BuildContext context) {
    return controller.send(title: context.l10n.broadcast);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.l10n.back_to_agents,
                    onPressed: controller.close,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Text(
                    context.l10n.broadcast,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: switch (state) {
                BroadcastStoreInitialState() => const Offstage(),
                BroadcastStoreLoadingState() => const Center(
                  child: CircularProgressIndicator(),
                ),
                BroadcastStoreFailureState() => BroadcastFailureComponent(
                  onRetry: controller.load,
                ),
                BroadcastStoreEmptyState() => const BroadcastEmptyComponent(),
                BroadcastStoreSuccessState(:final projects) =>
                  BroadcastSuccessComponent(
                    projects: projects,
                    selection: store.selection,
                    targets: store.targets,
                    messageController: store.messageController,
                    chatsOf: controller.chatsOf,
                    onToggle: controller.toggleProject,
                    onTargetSelected: controller.selectTarget,
                    onSend: () => onSend(context),
                  ),
              },
            ),
          ],
        );
      },
    );
  }
}
