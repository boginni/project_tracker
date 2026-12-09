import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_routes.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';
import 'src/ui/terminal/controllers/terminal_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  runApp(
    AppWidget(
      controller: AppController(
        AppDependencies.get(),
        appRoutes: AppRoutes(),
        terminalController: TerminalController(
          AppDependencies.get(),
          AppDependencies.get(),
          AppDependencies.get(),
          store: TerminalDockStore(),
        ),
      ),
    ),
  );
}
