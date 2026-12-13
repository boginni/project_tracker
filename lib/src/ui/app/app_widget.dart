import 'dart:ui' show AppExitResponse;
import 'package:app_design_system/app_design_system.dart';

import 'package:flutter/material.dart';
import 'package:app_l10n/app_l10n.dart';

import '../terminal/pages/terminal_dock_page.dart';
import 'controllers/app_controller.dart';
import 'extensions/theme_data_extensions.dart';
import 'extensions/appearance_settings_extensions.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: widget.controller.saveSettings,
      onExitRequested: onExitRequested,
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  void init() {}

  Future<AppExitResponse> onExitRequested() async {
    await widget.controller.saveSettings();

    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  ThemeData get lightTheme =>
      ThemeData.light(useMaterial3: true).withAppTheme();

  ThemeData get darkTheme => ThemeData.dark(useMaterial3: true).withAppTheme();

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;

    return StreamBuilder(
      stream: settings.changes,
      builder: (context, snapshot) {
        return MaterialApp.router(
          title: 'Project Tracker',
          locale: settings.locale,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settings.themeMode,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: widget.controller.appRoutes.routes,
          builder: (context, child) {
            return ThemeRegistryWidget(
              lightTheme: lightTheme,
              darkTheme: darkTheme,
              child: TerminalDockPage(
                controller: widget.controller.terminalController,
                child: child ?? const Offstage(),
              ),
            );
          },
        );
      },
    );
  }
}
