import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_version_entity.dart';
import '../../version_detail/version_detail_route.dart';
import '../components/versions_failure_component.dart';
import '../components/versions_success_component.dart';
import '../controllers/versions_controller.dart';
import '../controllers/versions_store.dart';

class VersionsPage extends StatefulWidget {
  const VersionsPage({
    super.key,
    required this.controller,
  });

  final VersionsController controller;

  @override
  State<VersionsPage> createState() => _VersionsPageState();
}

class _VersionsPageState extends State<VersionsPage> {
  VersionsController get controller => widget.controller;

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

  Future<void> onTapVersion(HarnessVersionEntity version) async {
    await context.pushRoute(VersionDetailRoute(hash: version.hash));
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.versions),
        actions: [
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
            VersionsStoreInitialState() => const Offstage(),
            VersionsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            VersionsStoreFailureState(:final failure) =>
              VersionsFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            VersionsStoreSuccessState(:final history) =>
              VersionsSuccessComponent(
                history: history,
                expandedPaths: controller.store.expandedPaths,
                commitStore: controller.commitStore,
                onToggleFile: controller.toggleFile,
                onCommit: controller.commit,
                onTapVersion: onTapVersion,
              ),
          };
        },
      ),
    );
  }
}
