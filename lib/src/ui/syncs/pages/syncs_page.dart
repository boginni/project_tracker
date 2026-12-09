import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../new_sync/new_sync_route.dart';
import '../../sync_detail/sync_detail_route.dart';
import '../components/syncs_empty_component.dart';
import '../components/syncs_failure_component.dart';
import '../components/syncs_success_component.dart';
import '../controllers/syncs_controller.dart';
import '../controllers/syncs_store.dart';

class SyncsPage extends StatefulWidget {
  const SyncsPage({
    super.key,
    required this.controller,
  });

  final SyncsController controller;

  @override
  State<SyncsPage> createState() => _SyncsPageState();
}

class _SyncsPageState extends State<SyncsPage> {
  SyncsController get controller => widget.controller;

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

  Future<void> onTapSync(SyncDetailEntity detail) async {
    await context.pushRoute(SyncDetailRoute(id: detail.sync.id));
    await controller.refresh();
  }

  Future<void> onNewSync() async {
    await context.pushRoute(NewSyncRoute());
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.sync),
        actions: [
          FilledButton.icon(
            onPressed: onNewSync,
            icon: const Icon(Icons.add),
            label: Text(context.l10n.new_sync),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            SyncsStoreInitialState() => const Offstage(),
            SyncsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            SyncsStoreFailureState(:final failure) => SyncsFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
            SyncsStoreEmptyState() => const SyncsEmptyComponent(),
            SyncsStoreSuccessState(:final syncs) => SyncsSuccessComponent(
              syncs: syncs,
              onTap: onTapSync,
            ),
          };
        },
      ),
    );
  }
}
