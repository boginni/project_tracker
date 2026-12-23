import 'package:feature_settings/feature_settings.dart';

import '../../broadcast/controllers/broadcast_controller.dart';
import '../../terminal/controllers/terminal_controller.dart';
import '../../wakatime_sync/controllers/wakatime_sync_controller.dart';
import '../app_routes.dart';

class AppController {
  final Settings settings;
  final AppRoutes appRoutes;
  final TerminalController terminalController;
  final BroadcastController broadcastController;
  final WakaTimeSyncController wakaTimeSyncController;

  const AppController(
    this.settings, {
    required this.appRoutes,
    required this.terminalController,
    required this.broadcastController,
    required this.wakaTimeSyncController,
  });

  Future<void> init() async {
    wakaTimeSyncController.start();
    await terminalController.moveSavedChatNames();
  }

  Future<void> saveSettings() => settings.flush();
}
