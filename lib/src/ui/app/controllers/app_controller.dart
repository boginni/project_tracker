import 'package:flutter/material.dart';

import '../../terminal/controllers/terminal_controller.dart';
import '../app_routes.dart';
import 'app_store.dart';

class AppController {
  final AppStore store;
  final AppRoutes appRoutes;
  final TerminalController terminalController;

  const AppController(
    this.store, {
    required this.appRoutes,
    required this.terminalController,
  });

  Future<void> init() async {}

  Future<void> setThemeMode(ThemeMode? themeMode) async {
    if (themeMode == null) {
      return;
    }

    store.themeMode = themeMode;
  }

  Future<void> setLocale(Locale? locale) async {
    if (locale == null) {
      return;
    }

    store.locale = locale;
  }
}
