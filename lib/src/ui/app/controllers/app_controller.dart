import 'package:feature_settings/feature_settings.dart';

import '../../broadcast/controllers/broadcast_controller.dart';
import '../../terminal/controllers/terminal_controller.dart';
import '../../workspace_dispatch/controllers/workspace_dispatch_controller.dart';
import '../app_routes.dart';

class AppController {
  final Settings settings;
  final AppRoutes appRoutes;
  final TerminalController terminalController;
  final BroadcastController broadcastController;
  final WorkspaceDispatchController workspaceDispatchController;

  const AppController(
    this.settings, {
    required this.appRoutes,
    required this.terminalController,
    required this.broadcastController,
    required this.workspaceDispatchController,
  });

  Future<void> init() async {
    workspaceDispatchController.start();
  }

  Future<void> saveSettings() => settings.flush();
}
