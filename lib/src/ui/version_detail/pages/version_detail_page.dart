import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/version_detail_failure_component.dart';
import '../components/version_detail_success_component.dart';
import '../controllers/version_detail_controller.dart';
import '../controllers/version_detail_store.dart';

class VersionDetailPage extends StatefulWidget {
  const VersionDetailPage({
    super.key,
    required this.controller,
  });

  final VersionDetailController controller;

  @override
  State<VersionDetailPage> createState() => _VersionDetailPageState();
}

class _VersionDetailPageState extends State<VersionDetailPage> {
  VersionDetailController get controller => widget.controller;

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
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            VersionDetailStoreInitialState() => const Offstage(),
            VersionDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            VersionDetailStoreFailureState(:final failure) =>
              VersionDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            VersionDetailStoreSuccessState(:final detail) =>
              VersionDetailSuccessComponent(
                detail: detail,
                onApplyToBehind: () => controller.applyToBehindProjects(
                  title: context.l10n.claude,
                ),
                onAskRefactor: (project) => controller.askRefactor(
                  project,
                  title: context.l10n.claude,
                ),
              ),
          };
        },
      ),
    );
  }
}
