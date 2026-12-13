import 'package:feature_settings/feature_settings.dart';

import '../../terminal/controllers/terminal_controller.dart';
import '../app_routes.dart';

class AppController {
  final Settings settings;
  final AppRoutes appRoutes;
  final TerminalController terminalController;

  const AppController(
    this.settings, {
    required this.appRoutes,
    required this.terminalController,
  });

  Future<void> init() async {}

  Future<void> saveSettings() => settings.flush();
}
