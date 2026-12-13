import 'package:app_terminal/app_terminal.dart';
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
    'given two sessions when closing the active one then it is killed and the other becomes active',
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
      expect(store.activeSessionId, first.id);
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

  testWidgets(
    'given an empty dock when it is open then the empty state shows the labels and app actions',
    (tester) async {
      store.isOpen = true;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TerminalDockView<_FakeTab>(
              controller: controller,
              tabBuilder: (context, tab) => Text(tab.title),
              onCloseTab: controller.removeTab,
              emptyActions: [
                TextButton(onPressed: () {}, child: const Text('New one')),
              ],
              child: const SizedBox(),
            ),
          ),
        ),
      );

      expect(find.text('No terminals open'), findsOneWidget);
      expect(find.text('New one'), findsOneWidget);

      controller.addTab(const _FakeTab('t1', 'My chat'));
      await tester.pump();

      expect(find.text('My chat'), findsNWidgets(2));
    },
  );
}
