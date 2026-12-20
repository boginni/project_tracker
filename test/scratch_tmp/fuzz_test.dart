import 'dart:async';
import 'dart:math';
import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/domain/repositories/agent_chat_repository.dart';
import 'package:project_tracker/src/domain/repositories/terminal_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/terminal/pages/terminal_dock_page.dart';

class _T extends Mock implements TerminalRepository {}

class _C extends Mock implements AgentChatRepository {}

class _S extends Mock implements Settings {}

class _P extends Mock implements TerminalProcess {}

void main() {
  for (var seed = 0; seed < 25; seed++) {
    testWidgets('fuzz $seed', (tester) async {
      tester.view
        ..physicalSize = const Size(1600, 900)
        ..devicePixelRatio = 1;
      final rnd = Random(seed);
      final store = TerminalDockStore<AgentChatStore>();
      var n = 0;
      final page = ValueNotifier(0);
      final controller = TerminalController(_T(), _C(), _S(), store: store);
      String? first;
      final log = <String>[];
      final old = FlutterError.onError!;
      FlutterError.onError = (d) {
        final t = '$d';
        if (first == null && t.contains('emantics')) {
          first = t;
          debugPrint(
            '@@@ seed $seed after ${log.length}: ${log.reversed.take(8).toList()}\n${first!.split('\n').take(40).join('\n')}',
          );
        }
      };
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) =>
              TerminalDockPage(controller: controller, child: child!),
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: page,
              builder: (context, v, _) => Row(
                children: [
                  IconButton(
                    tooltip: 'Toggle',
                    onPressed: controller.togglePanel,
                    icon: const Icon(Icons.terminal),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        for (var i = 0; i < 12 + v % 5; i++)
                          ListTile(
                            title: Text('Item $i $v'),
                            onTap: () {},
                            trailing: IconButton(
                              tooltip: 'Tip $i',
                              onPressed: () {},
                              icon: const Icon(Icons.add),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      Future<void> pumps() async {
        for (var i = 0, c = 1 + rnd.nextInt(5); i < c; i++) {
          if (rnd.nextInt(3) == 0) page.value++;
          await tester.pump(
            Duration(milliseconds: [0, 16, 50, 200][rnd.nextInt(4)]),
          );
        }
      }

      Future<void> hover(String tip) async {
        final f = find.byTooltip(tip).hitTestable();
        if (f.evaluate().isEmpty) return;
        log.add('hover $tip');
        await mouse.moveTo(tester.getCenter(f.first));
        await pumps();
      }

      for (var step = 0; step < 60 && first == null; step++) {
        if (!store.isOpen) {
          await hover('Toggle');
          log.add('open dock');
          if (rnd.nextBool()) page.value++;
          store.isOpen = true;
          await pumps();
        }
        await hover(
          const ['New chat', 'Ask Claude', 'New terminal', 'Hide terminals'][rnd
              .nextInt(4)],
        );
        if (rnd.nextBool()) page.value++;
        final busy = rnd.nextBool();
        if (rnd.nextInt(3) > 0) {
          log.add('chat busy=$busy');
          final c = AgentChatStore(id: 'c${n++}', title: 'Chat $n')
            ..isBusy = busy;
          if (rnd.nextBool())
            c.entries = const [
              UserChatEntryEntity('Q'),
              AssistantChatEntryEntity('A **b**'),
            ];
          store.addTab(c);
          await pumps();
          if (rnd.nextBool()) {
            log.add('entries');
            c.contextTokens = 5;
            c.isBusy = !busy;
            c.entries = const [
              UserChatEntryEntity('Q'),
              AssistantChatEntryEntity('A **b** [l](https://x.y)'),
            ];
            await pumps();
          }
          if (rnd.nextBool()) {
            await hover(
              const ['Copy', 'Collapse', 'Send', 'Close terminal'][rnd.nextInt(
                4,
              )],
            );
          }
        } else {
          log.add('terminal');
          final p = _P();
          final out = StreamController<String>();
          when(() => p.output).thenAnswer((_) => out.stream);
          when(() => p.exitCode).thenAnswer((_) => Completer<int>().future);
          controller.addSession(title: 'Shell ${n++}', process: p);
          await pumps();
        }
        if (rnd.nextBool()) {
          log.add('close all');
          for (final t in store.tabs) {
            store.removeTab(t.id);
          }
          for (final s in store.sessions) {
            store.removeSession(s.id);
          }
          await pumps();
        }
        if (rnd.nextInt(3) == 0) {
          await hover('Hide terminals');
          log.add('close dock');
          store.isOpen = false;
          await pumps();
        }
        if (rnd.nextInt(3) == 0) {
          await mouse.moveTo(const Offset(5, 5));
          await pumps();
        }
      }
      FlutterError.onError = old;
      tester.takeException();
      debugPrint('${first == null ? 'clean' : 'BROKE'} $seed');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    });
  }
}
