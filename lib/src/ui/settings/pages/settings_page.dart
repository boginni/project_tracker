import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/settings_failure_component.dart';
import '../components/settings_success_component.dart';
import '../controllers/settings_controller.dart';
import '../controllers/settings_store.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.controller,
  });

  final SettingsController controller;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsController get controller => widget.controller;

  SettingsStore get store => controller.store;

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
        title: Text(context.l10n.settings),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.state) {
            SettingsStoreInitialState() => const Offstage(),
            SettingsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            SettingsStoreFailureState(:final failure) =>
              SettingsFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            SettingsStoreSuccessState(:final chat) => SettingsSuccessComponent(
              chat: chat,
              isSaving: store.isSaving,
              onChatPermissionModeChanged: controller.setChatPermissionMode,
            ),
          };
        },
      ),
    );
  }
}
