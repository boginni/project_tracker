import 'package:app_terminal/app_terminal.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:async';
import 'dart:math';
import 'package:mocktail/mocktail.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/semantics.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';
import 'package:project_tracker/src/ui/app/app_dependencies.dart';
import 'package:project_tracker/src/ui/app/app_widget.dart';
import 'package:project_tracker/src/ui/app/controllers/app_controller.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _P extends Mock implements TerminalProcess {}

void main() {
  testWidgets('repro', (tester) async {
    tester.view
      ..physicalSize = const Size(3373, 1361)
      ..devicePixelRatio = 1;
    Future<void> settle(String step, [int n = 12]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final e = tester.takeException();
        if (e != null) {
          debugPrint('### $step: $e');
          if ('$e'.contains('semantics') || '$e'.contains('built')) return;
        }
      }
      debugPrint('ok $step');
    }

    final old = FlutterError.onError!;
    var bad = false;
    FlutterError.onError = (d) {
      final t = '$d';
      if (!bad && (t.contains('emantics') || t.contains('node.built'))) {
        bad = true;
        debugPrint('@@@ ${t.split('\n').take(60).join('\n')}');
      }
    };
    addTearDown(() => FlutterError.onError = old);
    AppDependencies.init();
    final settings = AppDependencies.get<Settings>();
    await tester.runAsync(settings.load);
    final controller = AppController(
      settings,
      appRoutes: AppDependencies.get(),
      terminalController: TerminalController(
        AppDependencies.get(),
        AppDependencies.get(),
        settings,
        store: TerminalDockStore(),
      ),
    );
    AppDependencies.registerSingleton(controller);
    await tester.pumpWidget(AppWidget(controller: controller));
    await settle('start', 30);
    controller.terminalController.togglePanel();
    await settle('dock');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    Future<void> hoverAll(String where) async {
      for (final t
          in find
              .byType(RawTooltip)
              .hitTestable()
              .evaluate()
              .toList()
              .take(25)) {
        if (!t.mounted) continue;
        final box = t.renderObject! as RenderBox;
        if (!box.attached) continue;
        await mouse.moveTo(box.localToGlobal(box.size.center(Offset.zero)));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
          final e = tester.takeException();
          if (e != null) debugPrint('### hover $where ${t.widget}: $e');
        }
      }
      await mouse.moveTo(Offset.zero);
      await settle('hovered $where', 3);
    }

    final store = controller.terminalController.store;
    List<ChatEntryEntity> entries(int n) => [
      for (var i = 0; i < n; i++) ...[
        UserChatEntryEntity('Question $i'),
        AssistantChatEntryEntity(
          'Answer **$i** with `code` and [a link](https://x.y)\n\n- one\n- two\n\n```dart\nfinal x = 1;\n```\n\n| a | b |\n|---|---|\n| 1 | 2 |',
        ),
        ToolChatEntryEntity(
          ChatToolUseBlockEntity(
            id: 't$i',
            toolName: 'Bash',
            summary: 'flutter test',
            input: const {'command': 'flutter test'},
          ),
          result: 'ok',
        ),
      ],
    ];

    final rail = find.byType(NavigationRail);
    final rnd = Random(const int.fromEnvironment('SEED'));
    var n = 0;
    final log = <String>[];
    bool broke() => bad;
    Future<void> pumps([int max = 5]) async {
      for (var i = 0, c = 1 + rnd.nextInt(max); i < c; i++) {
        if (rnd.nextInt(3) == 0)
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
        await tester.pump(
          Duration(milliseconds: [0, 16, 16, 50, 200][rnd.nextInt(5)]),
        );
        tester.takeException();
      }
    }

    Future<void> hover(Finder f, String w) async {
      f = f.hitTestable();
      final c = f.evaluate().length;
      if (c == 0) return;
      log.add('hover $w');
      await mouse.moveTo(tester.getCenter(f.at(rnd.nextInt(c))));
      await pumps();
    }

    final names = ['project_tracker', 'feature_lib', 'music_lib', 'violin_app'];
    final clock = Stopwatch()..start();
    while (!broke() && clock.elapsed.inSeconds < 85) {
      final op = rnd.nextInt(12);
      if (op == 0) {
        final i = rnd.nextInt(8);
        log.add('tab $i');
        if (rail.evaluate().isNotEmpty)
          tester.widget<NavigationRail>(rail).onDestinationSelected!(i);
        await pumps(8);
      }
      if (op == 1) {
        final f = find.text(names[rnd.nextInt(4)]).hitTestable();
        if (f.evaluate().isNotEmpty) {
          log.add('project');
          await tester.tap(f.first, kind: PointerDeviceKind.touch);
          await pumps(8);
        }
      }
      if (op == 2) {
        log.add('toggle');
        store.isOpen = !store.isOpen;
        await pumps();
      }
      if (op == 3 || op == 4) await hover(find.byType(RawTooltip), 'any');
      if (op == 5 || op == 6)
        await hover(
          find.byTooltip(
            const [
              'New chat',
              'Ask Claude',
              'New terminal',
              'Hide terminals',
              'Send',
              'Copy',
              'Collapse',
            ][rnd.nextInt(7)],
          ),
          'dock',
        );
      if (op == 7 || op == 8) {
        log.add('chat');
        final c = AgentChatStore(id: 'c${n++}', title: 'x · Chat with Claude')
          ..isBusy = rnd.nextBool();
        if (rnd.nextBool()) c.entries = entries(1 + rnd.nextInt(8));
        store.addTab(c);
        await pumps();
        c.contextTokens = 5;
        c.isBusy = !c.isBusy;
        c.entries = entries(1 + rnd.nextInt(8));
        await pumps();
      }
      if (op == 9) {
        log.add('terminal');
        final p = _P();
        final out = StreamController<String>();
        when(() => p.output).thenAnswer((_) => out.stream);
        when(() => p.exitCode).thenAnswer((_) => Completer<int>().future);
        controller.terminalController.addSession(
          title: 'Shell ${n++}',
          process: p,
        );
        out.add('hello\r\n\$ ');
        await pumps();
      }
      if (op == 10) {
        log.add('close all');
        for (final t in store.tabs) {
          store.removeTab(t.id);
        }
        for (final t in store.sessions) {
          store.removeSession(t.id);
        }
        await pumps();
      }
      if (op == 11) {
        final t = store.activeTab;
        if (t != null) {
          log.add('entries');
          t.isBusy = !t.isBusy;
          t.entries = entries(1 + rnd.nextInt(10));
          t.collapsedGroups = {rnd.nextInt(6)};
          await pumps();
        }
      }
    }
    debugPrint(
      'END bad=$bad steps=${log.length} last=${log.reversed.take(10).toList()}',
    );
  }, timeout: const Timeout(Duration(minutes: 8)));
}

extension on TerminalController {
  void stopTimersIfAny() {}
}
