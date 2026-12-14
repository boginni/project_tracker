import 'package:app_terminal/app_terminal.dart';
import 'package:go_router/go_router.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';

class TerminalDockRoute extends ShellRoute {
  TerminalDockRoute({required super.routes})
    : super(
        builder: (context, state, child) {
          return TerminalDockSpaceView(
            store:
                AppDependencies.get<AppController>().terminalController.store,
            child: child,
          );
        },
      );
}
