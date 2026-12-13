import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_terminal_process.dart';

void main() {
  late FakeTerminalProcess process;
  late TerminalSession session;

  Future<void> pumpPane(WidgetTester tester) async {
    process = FakeTerminalProcess();
    session = TerminalSession(id: '1', title: 'Claude', process: process)
      ..start(onExit: (_) {});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 400,
            child: TerminalPaneView(session: session, showInputBar: true),
          ),
        ),
      ),
    );
  }

  Future<void> output(WidgetTester tester, String text) async {
    process.outputController.add(text);
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
    'given a full-screen app with mouse reporting when the wheel turns then it gets wheel-up reports',
    (tester) async {
      await pumpPane(tester);
      await output(tester, '\x1b[?1049h\x1b[?1000h\x1b[?1002h\x1b[?1006h');
      process.written.clear();

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(find.byType(TerminalPaneView))),
      );
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -60)));
      await tester.pumpAndSettle();

      expect(process.written, isNotEmpty);
      expect(process.written.every((r) => r.startsWith('\x1b[<64;')), isTrue);
    },
  );

  testWidgets(
    'given an app redrawing in place when text is dragged over then the text stays until Resume',
    (tester) async {
      await pumpPane(tester);
      await output(
        tester,
        '\x1b[?1049h\x1b[?1000h\x1b[?1006h\x1b[Hfirst frame',
      );

      final start =
          tester.getTopLeft(find.byType(TerminalPaneView)) +
          const Offset(12, 12);
      final drag = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 150));
      await drag.moveBy(const Offset(60, 0));
      await drag.moveBy(const Offset(20, 0));
      await drag.up();
      await tester.pump();

      expect(session.isPaused, isTrue);
      expect(find.text('Output paused while text is selected'), findsOneWidget);
      expect(
        process.written.where((r) => r.endsWith('m')),
        isNotEmpty,
        reason: 'the press xterm forwarded is released',
      );

      await output(tester, '\x1b[?2026h\x1b[Hnext frame!\x1b[?2026l');
      expect(session.terminal.buffer.lines[0].toString(), startsWith('first'));

      await tester.tap(find.text('Resume'));
      await tester.pump();
      await tester.pump();

      expect(session.isPaused, isFalse);
      expect(session.terminal.buffer.lines[0].toString(), startsWith('next'));
    },
  );

  testWidgets('given selected text when right-clicking then Copy is offered', (
    tester,
  ) async {
    await pumpPane(tester);
    await output(tester, 'hello');
    session.selectAll();
    await tester.pump();

    final pointer = TestPointer(
      2,
      PointerDeviceKind.mouse,
      null,
      kSecondaryButton,
    );
    final center = tester.getCenter(find.byType(TerminalPaneView));
    await tester.sendEventToBinding(pointer.down(center));
    await tester.sendEventToBinding(pointer.up());
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsWidgets);
    expect(find.text('Paste'), findsOneWidget);
  });

  testWidgets(
    'given lines of plain text and a box-drawing character when painting then each same-style text run is one paragraph',
    (tester) async {
      await pumpPane(tester);
      await output(tester, 'hello world\r\na\u2500b\r\n\x1b[31mred\x1b[0m ok');

      final view = tester.renderObject(
        find.descendant(
          of: find.byType(TerminalPaneView),
          matching: find.byWidgetPredicate(
            (widget) => widget.runtimeType.toString() == '_TerminalView',
          ),
        ),
      );

      expect(view, paintsExactlyCountTimes(#drawParagraph, 6));
    },
  );

  testWidgets(
    'given the input bar when typing and pressing Enter then the line is sent and the box cleared',
    (tester) async {
      await pumpPane(tester);
      process.written.clear();

      await tester.enterText(find.byType(TextField), 'flutter doctor');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 50));

      expect(process.written, ['flutter doctor', '\r']);
      expect(session.inputController.text, isEmpty);
    },
  );
}
