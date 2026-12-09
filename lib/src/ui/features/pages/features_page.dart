import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/features_empty_component.dart';
import '../components/features_failure_component.dart';
import '../components/features_success_component.dart';
import '../controllers/features_controller.dart';
import '../controllers/features_store.dart';

class FeaturesPage extends StatefulWidget {
  const FeaturesPage({
    super.key,
    required this.controller,
  });

  final FeaturesController controller;

  @override
  State<FeaturesPage> createState() => _FeaturesPageState();
}

class _FeaturesPageState extends State<FeaturesPage> {
  FeaturesController get controller => widget.controller;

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
        title: Text(context.l10n.features),
        actions: [
          IconButton(
            tooltip: context.l10n.refresh,
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          final store = controller.store;

          return switch (store.state) {
            FeaturesStoreInitialState() => const Offstage(),
            FeaturesStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            FeaturesStoreFailureState(:final failure) =>
              FeaturesFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            FeaturesStoreEmptyState() => const FeaturesEmptyComponent(),
            FeaturesStoreSuccessState(:final map) => FeaturesSuccessComponent(
              map: map,
              selection: store.selection,
              onSelect: controller.select,
              onClearSelection: controller.clearSelection,
            ),
          };
        },
      ),
    );
  }
}
