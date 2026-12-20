import 'package:app_terminal/app_terminal.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xterm/xterm.dart' as xterm;

import 'fake_terminal_process.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeTerminalProcess process;
  late List<VoidCallback> frames;
  late TerminalSession session;
  late int writes;

  void runFrames() {
    final pending = [...frames];
    frames.clear();
    for (final frame in pending) {
      frame();
    }
  }

  String screen() => [
    for (var y = 0; y < session.terminal.viewHeight; y++)
      session.terminal.buffer.lines[y].toString().trimRight(),
  ].where((line) => line.isNotEmpty).join('|');

  setUp(() {
    process = FakeTerminalProcess();
    frames = [];
    writes = 0;
    session = TerminalSession(
      id: '1',
      title: 'Shell',
      process: process,
      scheduleFlush: frames.add,
    )..start(onExit: (_) {});
    session.terminal.addListener(() => writes++);
  });

  test(
    'given several chunks in one frame when the frame runs then xterm gets one write',
    () async {
      process.outputController
        ..add('one ')
        ..add('two ')
        ..add('three');
      await pumpEventQueue();

      expect(frames, hasLength(1));
      runFrames();

      expect(writes, 1);
      expect(screen(), 'one two three');
    },
  );

  test(
    'given a synchronized update when it is still being written then the screen keeps the last whole frame',
    () async {
      process.outputController.add('old\r\n\x1b[?2026h\x1b[H\x1b[2Jne');
      await pumpEventQueue();
      runFrames();

      expect(screen(), 'old');

      process.outputController.add('w\x1b[?2026l');
      await pumpEventQueue();
      runFrames();

      expect(screen(), 'new');
    },
  );

  test(
    'given a synchronized update that never ends when the timeout passes then it is shown',
    () {
      fakeAsync((async) {
        process.outputController.add('\x1b[?2026hstuck');
        async.flushMicrotasks();
        runFrames();
        expect(screen(), '');

        async.elapse(const Duration(milliseconds: 250));

        expect(screen(), 'stuck');
      });
    },
  );

  test(
    'given selected text when output arrives then it is held until the selection is cleared',
    () async {
      process.outputController.add('hello');
      await pumpEventQueue();
      runFrames();
      session.selectAll();

      expect(session.isPaused, isTrue);

      process.outputController.add(' world');
      await pumpEventQueue();
      runFrames();

      expect(screen(), 'hello');

      session.clearSelection();
      runFrames();

      expect(session.isPaused, isFalse);
      expect(screen(), 'hello world');
    },
  );

  test(
    'given selected text when the user types then the selection is cleared and the key sent',
    () {
      session.selectAll();

      session.terminal.textInput('a');

      expect(session.hasSelection, isFalse);
      expect(process.written, ['a']);
    },
  );

  test(
    'given an app with SGR mouse reporting when the wheel turns then the report uses buttons 64 and 65',
    () async {
      process.outputController.add('\x1b[?1049h\x1b[?1000h\x1b[?1006h');
      await pumpEventQueue();
      runFrames();

      session.terminal
        ..mouseInput(
          xterm.TerminalMouseButton.wheelUp,
          xterm.TerminalMouseButtonState.down,
          const xterm.CellOffset(4, 2),
        )
        ..mouseInput(
          xterm.TerminalMouseButton.wheelDown,
          xterm.TerminalMouseButtonState.down,
          const xterm.CellOffset(4, 2),
        );

      expect(process.written, ['\x1b[<64;5;3M', '\x1b[<65;5;3M']);
    },
  );

  test(
    'given a press with no release when releasing then the release is sent once',
    () {
      session
        ..send('\x1b[<0;7;3M')
        ..releasePendingPress()
        ..releasePendingPress();

      expect(process.written, ['\x1b[<0;7;3M', '\x1b[<0;7;3m']);
    },
  );

  test(
    'given a click already released when releasing then nothing more is sent',
    () {
      session
        ..send('\x1b[<0;7;3M')
        ..send('\x1b[<0;7;3m')
        ..releasePendingPress();

      expect(process.written, hasLength(2));
    },
  );

  test(
    'given a stream of resizes when dragging then the first is sent at once and the rest once settled',
    () {
      fakeAsync((async) {
        session.terminal.resize(80, 24);
        session.terminal.resize(90, 24);
        session.terminal.resize(100, 24);

        expect(process.sizes, [(80, 24)]);

        async.elapse(const Duration(milliseconds: 100));

        expect(process.sizes, [(80, 24), (100, 24)]);
      });
    },
  );

  test('given a session when closed then the process is killed', () {
    session.close();

    expect(process.killed, isTrue);
  });

  test(
    'given typed text when sending input then the text goes first and Enter a moment later',
    () {
      fakeAsync((async) {
        session.inputController.text = 'hello';
        session.sendInput();

        expect(process.written, ['hello']);
        expect(session.inputController.text, isEmpty);

        async.elapse(const Duration(milliseconds: 30));

        expect(process.written, ['hello', '\r']);
      });
    },
  );

  test(
    'given an Enter still pending when sending again then it is sent before the new text',
    () {
      fakeAsync((async) {
        session.inputController.text = 'one';
        session.sendInput();
        session.inputController.text = 'two';
        session.sendInput();
        async.elapse(const Duration(milliseconds: 30));

        expect(process.written, ['one', '\r', 'two', '\r']);
      });
    },
  );

  test('given an empty input when sending then only Enter is sent', () {
    session.sendInput();

    expect(process.written, ['\r']);
  });

  test(
    'given an app with bracketed paste when sending several lines then they are pasted as one block',
    () async {
      process.outputController.add('\x1b[?2004h');
      await pumpEventQueue();
      runFrames();

      fakeAsync((async) {
        session.inputController.text = 'a\nb';
        session.sendInput();
        async.elapse(const Duration(milliseconds: 30));
      });

      expect(process.written.join(), '\x1b[200~a\nb\x1b[201~\r');
    },
  );

  test(
    'given sent inputs when recalling then isOlder ones come back and the newest step returns to empty',
    () {
      fakeAsync((async) {
        for (final text in ['ls', 'pwd']) {
          session.inputController.text = text;
          session.sendInput();
          async.elapse(const Duration(milliseconds: 30));
        }

        session.recallInput(isOlder: true);
        expect(session.inputController.text, 'pwd');
        session.recallInput(isOlder: true);
        expect(session.inputController.text, 'ls');
        session.recallInput(isOlder: false);
        expect(session.inputController.text, 'pwd');
        session.recallInput(isOlder: false);
        expect(session.inputController.text, isEmpty);
      });
    },
  );

  test(
    'given words separated by cursor jumps instead of spaces when selecting the line then the copy keeps the gaps as spaces',
    () async {
      process.outputController.add('one\x1b[2Ctwo   \r\nthree');
      await pumpEventQueue();
      runFrames();

      session.viewController.setSelection(
        session.terminal.buffer.createAnchor(0, 0),
        session.terminal.buffer.createAnchor(
          session.terminal.viewWidth,
          1,
        ),
      );

      expect(session.selectedText, 'one  two\nthree');
    },
  );
}
