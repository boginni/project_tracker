import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_terminal_process.dart';

class _FakeTab implements DockTab {
  const _FakeTab(this.id, this.title);

  @override
  final String id;

  @override
  final String title;
}

void main() {
  late TerminalDockStore<_FakeTab> store;
  late TerminalDockController<_FakeTab> controller;
  late FakeTerminalProcess process;

  setUp(() {
    store = TerminalDockStore();
    controller = TerminalDockController(store: store);
    process = FakeTerminalProcess();
  });

  test(
    'given a process when adding a session then it becomes active and the panel opens',
    () {
      final session = controller.addSession(title: 'Shell', process: process);

      expect(store.isOpen, isTrue);
      expect(store.activeSession, session);
      expect(store.section, DockSectionEnum.agents);
      session.close();
    },
  );

  testWidgets(
    'given a session when the process prints and the user types then both flow on the next frame',
    (tester) async {
      final session = controller.addSession(title: 'Shell', process: process);

      process.outputController.add('hello from pty');
      await tester.pump();
      await tester.pump();
      session.terminal.textInput('ls');

      expect(session.terminal.buffer.getText(), contains('hello from pty'));
      expect(process.written.join(), 'ls');
      session.close();
    },
  );

  test(
    'given a session when its process exits then the exit code is kept',
    () async {
      final session = controller.addSession(title: 'Shell', process: process);

      process.exitCompleter.complete(3);
      await Future<void>.delayed(Duration.zero);

      expect(store.exitCodeOf(session.id), 3);
    },
  );

  test(
    'given two agent sessions when closing the active one then it is killed and the agents show their cards',
    () async {
      final first = controller.addSession(title: 'first', process: process);
      await Future<void>.delayed(const Duration(microseconds: 2));
      final secondProcess = FakeTerminalProcess();
      final second = controller.addSession(
        title: 'second',
        process: secondProcess,
      );

      await controller.closeSession(second.id);

      expect(secondProcess.killed, isTrue);
      expect(store.sessions.map((s) => s.id), [first.id]);
      expect(store.activeSessionId, isNull);
    },
  );

  test(
    'given an open tab when showing the agents then nothing is open and the agents section is shown',
    () {
      controller
        ..addSession(
          title: 'Run',
          process: process,
          runCommand: 'flutter run',
        )
        ..addTab(const _FakeTab('t1', 'Chat'))
        ..selectSection(DockSectionEnum.runs)
        ..showAgents();

      expect(store.section, DockSectionEnum.agents);
      expect(store.activeTab, isNull);
      expect(store.activeSessionId, isNull);
      store.sessions.single.close();
    },
  );

  test(
    'given a tab added without showing it when adding then it is listed but not opened',
    () {
      controller.addTab(const _FakeTab('t1', 'Chat'), isShown: false);

      expect(store.tabs.single.id, 't1');
      expect(store.activeTab, isNull);
      expect(store.isOpen, isTrue);
    },
  );

  test(
    'given a failure when showing it then the panel opens with it and the next session clears it',
    () {
      controller.showFailure('boom');

      expect(store.isOpen, isTrue);
      expect(store.failure, 'boom');

      controller.addSession(title: 'Shell', process: process).close();

      expect(store.failure, isNull);
    },
  );

  test('given a width when resizing the panel then it stays within bounds', () {
    controller.resizePanel(-10000);
    expect(store.panelWidth, TerminalDockStore.minPanelWidth);

    controller.resizePanel(100000);
    expect(store.panelWidth, TerminalDockStore.maxPanelWidth);
  });

  test(
    'given a run session when using its controls then the keys and the run command reach the terminal',
    () {
      final session = controller.addSession(
        title: 'app · Run (linux)',
        process: process,
        runCommand: "flutter run -d 'linux'",
      );

      controller.sendKey(session.id, 'r');
      controller.runAgain(session.id);

      expect(store.section, DockSectionEnum.runs);
      expect(process.written, ['r', "flutter run -d 'linux'\r"]);
      session.close();
    },
  );

  test(
    'given an agent session and a run when switching sections then each section keeps its own tabs and selection',
    () async {
      final agent = controller.addSession(title: 'Claude', process: process);
      await Future<void>.delayed(const Duration(microseconds: 2));
      final run = controller.addSession(
        title: 'Run',
        process: FakeTerminalProcess(),
        runCommand: 'flutter run',
      );

      expect(store.sessionsIn(DockSectionEnum.runs), [run]);
      expect(store.sessionsIn(DockSectionEnum.agents), [agent]);

      controller.selectSection(DockSectionEnum.agents);
      expect(store.activeSessionId, agent.id);

      await controller.closeSession(run.id);
      controller.selectSection(DockSectionEnum.runs);
      expect(store.activeSessionId, isNull);
      agent.close();
    },
  );

  test(
    'given a tab when adding and removing it then it is shown in agents and returned on removal',
    () {
      const tab = _FakeTab('t1', 'Chat');

      controller.addTab(tab);

      expect(store.activeTab, tab);
      expect(store.tabsIn(DockSectionEnum.runs), isEmpty);
      expect(controller.removeTab('t1'), tab);
      expect(store.tabs, isEmpty);
      expect(store.activeSessionId, isNull);
    },
  );

  group('overlay', () {
    late int pageLayouts;

    Future<void> pumpDock(WidgetTester tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      pageLayouts = 0;

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: TerminalDockSpaceView(
            store: store,
            child: Scaffold(
              body: LayoutBuilder(
                builder: (context, constraints) {
                  pageLayouts++;

                  return Align(
                    alignment: Alignment.topLeft,
                    child: TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) => const Text('A dialog'),
                      ),
                      child: const Text('Page button'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      final entry = OverlayEntry(
        builder: (context) => TerminalDockOverlayView<_FakeTab>(
          controller: controller,
          tabBuilder: (context, tab) => Text(tab.title),
          tabCardBuilder: (context, tab) => Text('Card ${tab.title}'),
          onCloseTab: controller.removeTab,
          emptyActions: [
            TextButton(onPressed: () {}, child: const Text('New one')),
          ],
        ),
      );
      addTearDown(() {
        entry
          ..remove()
          ..dispose();
      });
      navigatorKey.currentState!.overlay!.insert(entry);
      await tester.pump();
    }

    testWidgets(
      'given an empty dock when it is open then the empty state shows the labels and app actions',
      (tester) async {
        await pumpDock(tester);
        expect(find.text('No terminals open'), findsNothing);

        controller.togglePanel();
        await tester.pump();

        expect(find.text('No terminals open'), findsOneWidget);
        expect(find.text('New one'), findsOneWidget);

        controller.addTab(const _FakeTab('t1', 'My chat'));
        await tester.pump();

        expect(find.text('My chat'), findsNWidgets(2));
      },
    );

    testWidgets(
      'given an open tab when going back then its card shows instead of it',
      (tester) async {
        await pumpDock(tester);
        controller.addTab(const _FakeTab('t1', 'My chat'));
        await tester.pump();

        await tester.tap(find.byTooltip('Back to agents'));
        await tester.pump();

        expect(find.text('Card My chat'), findsOneWidget);
        expect(find.text('My chat'), findsNothing);
      },
    );

    testWidgets(
      'given a page when the dock opens, resizes and closes then they share the width and the page is laid out once for each',
      (tester) async {
        tester.view
          ..physicalSize = const Size(1600, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpDock(tester);
        final page = find.byType(Scaffold);
        var layouts = pageLayouts;

        controller.togglePanel();
        await tester.pump();

        expect(tester.getSize(page).width, 1600 - 640);
        expect(pageLayouts, ++layouts);

        final drag = await tester.startGesture(
          tester.getCenter(find.byType(TerminalResizeHandleWidget)),
        );
        for (var step = 0; step < 10; step++) {
          await drag.moveBy(const Offset(-20, 0));
          await tester.pump();
        }

        expect(store.panelWidth, greaterThan(640));
        expect(pageLayouts, layouts);

        await drag.up();
        await tester.pump();

        expect(tester.getSize(page).width, 1600 - store.panelWidth);
        expect(pageLayouts, ++layouts);

        controller.togglePanel();
        await tester.pump();

        expect(tester.getSize(page).width, 1600);
        expect(pageLayouts, ++layouts);
      },
    );

    testWidgets(
      'given a narrow window when the dock opens then the page keeps its minimum width',
      (tester) async {
        await pumpDock(tester);

        controller.togglePanel();
        await tester.pump();

        expect(
          tester.getSize(find.byType(Scaffold)).width,
          TerminalDockStore.minPageWidth,
        );
        expect(
          tester.getTopLeft(find.byType(TerminalResizeHandleWidget)).dx,
          TerminalDockStore.minPageWidth,
        );
      },
    );

    testWidgets(
      'given an open dock when the page beside it is used then it answers and the dock stays on top',
      (tester) async {
        await pumpDock(tester);
        controller
          ..resizePanel(-10000)
          ..togglePanel();
        await tester.pump();

        await tester.tap(find.text('Page button'));
        await tester.pumpAndSettle();

        expect(find.text('A dialog'), findsOneWidget);
        expect(find.text('New one').hitTestable(), findsOneWidget);
      },
    );

    testWidgets(
      'given a session in the dock when right-clicking it then its menu opens above the dock',
      (tester) async {
        await pumpDock(tester);
        final session = controller.addSession(title: 'Shell', process: process);
        await tester.pump();

        await tester.tap(
          find.byType(TerminalPaneView),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(find.text('Select all').hitTestable(), findsOneWidget);

        await tester.tap(find.text('Select all'));
        await tester.pumpAndSettle();

        expect(session.hasSelection, isTrue);
        expect(find.text('Select all'), findsNothing);

        await controller.closeSession(session.id);
        await tester.pump();
      },
    );
  });
}
