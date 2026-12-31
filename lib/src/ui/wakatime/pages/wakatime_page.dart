import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/wakatime_failure_component.dart';
import '../components/wakatime_key_missing_component.dart';
import '../components/wakatime_success_component.dart';
import '../controllers/wakatime_controller.dart';
import '../controllers/wakatime_store.dart';

class WakaTimePage extends StatefulWidget {
  const WakaTimePage({super.key, required this.controller});

  final WakaTimeController controller;

  @override
  State<WakaTimePage> createState() => _WakaTimePageState();
}

class _WakaTimePageState extends State<WakaTimePage> {
  WakaTimeController get controller => widget.controller;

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
        title: Text(context.l10n.wakatime),
        actions: [
          IconButton(
            tooltip: context.l10n.refresh,
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            WakaTimeStoreInitialState() => const Offstage(),
            WakaTimeStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WakaTimeStoreFailureState(:final failure) =>
              WakaTimeFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            WakaTimeStoreKeyMissingState() => WakaTimeKeyMissingComponent(
              store: controller.store,
              onSave: controller.saveKey,
            ),
            WakaTimeStoreSuccessState(:final today) => WakaTimeSuccessComponent(
              today: today,
            ),
          };
        },
      ),
    );
  }
}
