import 'package:app_terminal/app_terminal.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';
import 'src/ui/broadcast/controllers/broadcast_controller.dart';
import 'src/ui/broadcast/controllers/broadcast_store.dart';
import 'src/ui/terminal/controllers/terminal_controller.dart';
import 'src/ui/workspace_dispatch/controllers/workspace_dispatch_controller.dart';
import 'src/ui/workspace_dispatch/controllers/workspace_dispatch_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  final settings = AppDependencies.get<Settings>();

  final loadResult = await settings.load();

  settings.failures.listen((failure) => failure.throwError());

  final terminalController = TerminalController(
    AppDependencies.get(),
    AppDependencies.get(),
    settings,
    AppDependencies.get(),
    store: TerminalDockStore(),
  );

  final controller = AppController(
    settings,
    appRoutes: AppDependencies.get(),
    terminalController: terminalController,
    broadcastController: BroadcastController(
      AppDependencies.get(),
      store: BroadcastStore(),
      terminalController: terminalController,
    ),
    workspaceDispatchController: WorkspaceDispatchController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: WorkspaceDispatchStore(),
      terminalController: terminalController,
    ),
  );

  AppDependencies.registerSingleton(controller);

  runApp(AppWidget(controller: controller));

  if (loadResult.isFailure) {
    loadResult.failure.throwError();
  }
}
