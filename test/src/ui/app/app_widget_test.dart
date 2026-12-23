import 'dart:io';
import 'dart:async';

import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/repositories/terminal_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/app/app_dependencies.dart';
import 'package:project_tracker/src/ui/broadcast/controllers/broadcast_controller.dart';
import 'package:project_tracker/src/ui/broadcast/controllers/broadcast_store.dart';
import 'package:project_tracker/src/ui/app/app_routes.dart';
import 'package:project_tracker/src/ui/app/app_widget.dart';
import 'package:project_tracker/src/ui/app/controllers/app_controller.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/terminal/terminal_dock_route.dart';
import 'package:project_tracker/src/domain/repositories/wakatime_repository.dart';
import 'package:project_tracker/src/ui/wakatime_sync/controllers/wakatime_sync_controller.dart';
import 'package:project_tracker/src/ui/wakatime_sync/controllers/wakatime_sync_store.dart';
import 'package:feature_agent/feature_agent.dart';

class _MockTerminalRepository extends Mock implements TerminalRepository {}

class _MockAgentChatRepository extends Mock implements AgentChatRepository {}

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockWakaTimeRepository extends Mock implements WakaTimeRepository {}

class _FakeAppRoutes extends AppRoutes {
  @override
  late final GoRouter routes = GoRouter(
    navigatorKey: navigatorKey,
    routes: [
      TerminalDockRoute(
        routes: [
          GoRoute(path: '/', builder: (context, state) => const _Page('first')),
          GoRoute(
            path: '/second',
            builder: (context, state) => const _Page('second'),
          ),
        ],
      ),
    ],
  );
}

class _Page extends StatelessWidget {
  const _Page(this.name);

  final String name;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Focus(autofocus: true, child: Text(name)));
}

void main() {
  testWidgets(
    'given the app when pressing Ctrl+` and navigating then the dock toggles and stays open across pages',
    (tester) async {
      final settings = Settings(
        InMemorySettingsDatasource(),
        plugins: const [AppearanceSettings(), ProjectTrackerSettings()],
      );
      final routes = _FakeAppRoutes();
      final store = TerminalDockStore<AgentChatStore>();
      final dock = find.byIcon(Icons.keyboard_double_arrow_right);

      Future<void> pressShortcut() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.backquote);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
      }

      await settings.load();
      final terminalController = TerminalController(
        _MockTerminalRepository(),
        _MockAgentChatRepository(),
        settings,
        _MockProjectRepository(),
        AgentChatHistoryRepositoryImpl(
          AgentChatHistoryDatasource(
            '${Directory.systemTemp.path}/app_widget_test_missing_chats',
          ),
        ),
        const AgentProviderEntity(
          id: 'claude',
          name: 'Claude Code',
          defaultModel: 'm',
        ),
        store: store,
      );
      final wakaTime = _MockWakaTimeRepository();
      final wakaTimeSyncStore = WakaTimeSyncStore();
      when(
        wakaTime.syncAgentActivity,
      ).thenAnswer((_) async => const Result.success(null));
      final controller = AppController(
        settings,
        appRoutes: routes,
        terminalController: terminalController,
        broadcastController: BroadcastController(
          _MockProjectRepository(),
          store: BroadcastStore(),
          terminalController: terminalController,
        ),
        wakaTimeSyncController: WakaTimeSyncController(
          wakaTime,
          store: wakaTimeSyncStore,
        ),
      );
      addTearDown(wakaTimeSyncStore.dispose);
      AppDependencies.registerSingleton(controller);
      await tester.pumpWidget(AppWidget(controller: controller));
      await tester.pumpAndSettle();
      expect(dock, findsNothing);

      await pressShortcut();
      expect(dock.hitTestable(), findsOneWidget);

      final narrowed = tester.getSize(find.byType(Scaffold)).width;
      expect(narrowed, lessThan(800));

      unawaited(routes.routes.push('/second'));
      await tester.pumpAndSettle();
      expect(find.text('second'), findsOneWidget);
      expect(tester.getSize(find.byType(Scaffold)).width, narrowed);
      expect(dock.hitTestable(), findsOneWidget);

      await pressShortcut();
      expect(dock, findsNothing);
      expect(tester.getSize(find.byType(Scaffold)).width, 800);

      routes.routes.pop();
      await tester.pumpAndSettle();
      expect(find.text('first'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    },
  );
}
