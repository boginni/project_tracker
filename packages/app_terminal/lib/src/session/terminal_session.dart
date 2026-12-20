import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:xterm/xterm.dart' as xterm;

import '../process/terminal_process.dart';
import '../records/terminal_size_record.dart';
import 'synchronized_output_buffer.dart';

class TerminalSession extends ChangeNotifier {
  TerminalSession({
    required this.id,
    required this.title,
    required this.process,
    this.maxLines = 10000,
    this.pauseOnSelection = true,
    this.scheduleFlush = scheduleOnNextFrame,
    this.synchronizedUpdateTimeout = const Duration(milliseconds: 200),
    this.resizeDelay = const Duration(milliseconds: 80),
    this.maxHeldLength = 1 << 21,
    this.submitDelay = const Duration(milliseconds: 30),
  });

  final String id;
  final String title;
  final TerminalProcess process;
  final int maxLines;
  final bool pauseOnSelection;
  final void Function(VoidCallback callback) scheduleFlush;
  final Duration synchronizedUpdateTimeout;
  final Duration resizeDelay;
  final int maxHeldLength;
  final Duration submitDelay;

  late final terminal = xterm.Terminal(maxLines: maxLines);
  final viewController = xterm.TerminalController();
  final scrollController = ScrollController();
  final _output = SynchronizedOutputBuffer();
  final inputController = TextEditingController();
  late final inputFocusNode = FocusNode(onKeyEvent: _onInputKey);
  final _inputHistory = <String>[];
  int? _historyIndex;
  Timer? _submitTimer;

  StreamSubscription<String>? _outputSubscription;
  Timer? _synchronizedUpdateTimer;
  Timer? _resizeTimer;
  TerminalSizeRecord? _sentSize;
  String? _pendingPress;
  var _isFlushScheduled = false;
  var _isPaused = false;

  static final _wheelReport = RegExp(r'\x1b\[<(6[89]|7[01]);');
  static final _sgrPress = RegExp(r'\x1b\[<0;(\d+;\d+)M');
  static final _sgrRelease = RegExp(r'\x1b\[<(0|3);\d+;\d+m');

  static void scheduleOnNextFrame(VoidCallback callback) {
    SchedulerBinding.instance.scheduleFrameCallback((_) => callback());
  }

  bool get isPaused => _isPaused;

  bool get hasSelection => viewController.selection != null;

  void start({required void Function(int exitCode) onExit}) {
    terminal.onOutput = send;
    terminal.onResize = (columns, rows, pixelWidth, pixelHeight) =>
        _resizeProcess(columns, rows);
    viewController.addListener(_onSelectionChanged);
    _outputSubscription = process.output.listen(_onOutput);
    unawaited(process.exitCode.then(onExit));
  }

  void send(String input) {
    final fixed = input.replaceAllMapped(
      _wheelReport,
      (match) => '\x1b[<${int.parse(match[1]!) - 4};',
    );

    if (_sgrRelease.hasMatch(fixed)) {
      _pendingPress = null;
    } else if (_sgrPress.firstMatch(fixed) case final press?) {
      _pendingPress = press[1];
    }

    if (fixed.startsWith('\x1b[<') == false && hasSelection) {
      viewController.clearSelection();
    }

    process.write(fixed);
  }

  void sendInput() {
    final text = inputController.text;

    inputController.clear();
    _historyIndex = null;
    _flushSubmit();

    if (text.isEmpty) {
      send('\r');
      return;
    }

    _inputHistory
      ..remove(text)
      ..add(text);

    if (text.contains('\n')) {
      paste(text);
    } else {
      send(text);
    }

    _submitTimer = Timer(submitDelay, _flushSubmit);
  }

  void _flushSubmit() {
    if (_submitTimer case final timer?) {
      timer.cancel();
      _submitTimer = null;
      send('\r');
    }
  }

  void recallInput({required bool isOlder}) {
    if (_inputHistory.isEmpty) {
      return;
    }

    final newestIndex = _inputHistory.length - 1;
    final shownIndex = _historyIndex;
    final int? index;

    if (isOlder) {
      index = shownIndex == null ? newestIndex : math.max(shownIndex - 1, 0);
    } else {
      index = shownIndex == null || shownIndex == newestIndex
          ? null
          : shownIndex + 1;
    }

    _historyIndex = index;
    final text = index == null ? '' : _inputHistory[index];

    inputController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  KeyEventResult _onInputKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }

    final keyboard = HardwareKeyboard.instance;
    final isSingleLine = !inputController.text.contains('\n');

    switch (event.logicalKey) {
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when !keyboard.isShiftPressed:
        sendInput();
      case LogicalKeyboardKey.escape:
        send('\x1b');
      case LogicalKeyboardKey.keyC
          when keyboard.isControlPressed && inputController.text.isEmpty:
        send('\x03');
      case LogicalKeyboardKey.arrowUp when isSingleLine:
        recallInput(isOlder: true);
      case LogicalKeyboardKey.arrowDown when isSingleLine:
        recallInput(isOlder: false);
      default:
        return KeyEventResult.ignored;
    }

    return KeyEventResult.handled;
  }

  void releasePendingPress() {
    if (_pendingPress case final position?) {
      _pendingPress = null;
      process.write('\x1b[<0;${position}m');
    }
  }

  void paste(String text) {
    viewController.clearSelection();
    terminal.paste(text);
  }

  Future<void> pasteFromClipboard() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);

    if (clipboard?.text case final text? when text.isNotEmpty) {
      paste(text);
    }
  }

  String? get selectedText {
    final selection = viewController.selection;

    return selection == null ? null : _textOf(selection);
  }

  String _textOf(xterm.BufferRange range) {
    final buffer = terminal.buffer;
    final normalized = range.normalized;
    final lines = <String>[];

    for (final segment in normalized.toSegments()) {
      if (segment.line < 0 || segment.line >= buffer.height) {
        continue;
      }

      final line = buffer.lines[segment.line];
      final start = segment.start ?? 0;
      final end = (segment.end ?? line.length).clamp(0, line.length);
      final text = StringBuffer();

      for (var i = start; i < end; i++) {
        final codePoint = line.getCodePoint(i);

        if (codePoint != 0) {
          text.writeCharCode(codePoint);
        } else if (i == 0 || line.getWidth(i - 1) != 2) {
          text.write(' ');
        }
      }

      final isContinuation =
          lines.isNotEmpty &&
          segment.line != normalized.begin.y &&
          line.isWrapped;

      if (isContinuation) {
        lines.last = '${lines.last}$text';
      } else {
        lines.add(text.toString());
      }
    }

    return lines.map((line) => line.trimRight()).join('\n');
  }

  Future<void> copySelection() async {
    if (selectedText case final text? when text.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  void selectAll() {
    viewController.setSelection(
      terminal.buffer.createAnchor(0, 0),
      terminal.buffer.createAnchor(
        terminal.viewWidth,
        terminal.buffer.lines.length - 1,
      ),
    );
  }

  void clearSelection() {
    viewController.clearSelection();
  }

  void scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.jumpTo(scrollController.position.maxScrollExtent);
    }
  }

  void _onOutput(String chunk) {
    _output.add(chunk);

    if (_isPaused && _output.length > maxHeldLength) {
      viewController.clearSelection();
    }

    _requestFlush();
  }

  void _requestFlush() {
    if (_isFlushScheduled) {
      return;
    }

    _isFlushScheduled = true;
    scheduleFlush(() {
      _isFlushScheduled = false;
      _flushOutput();
    });
  }

  void _flushOutput() {
    if (_isPaused) {
      return;
    }

    if (_output.hasReady) {
      terminal.write(_output.takeReady());
    }

    if (_output.isHolding == false) {
      _synchronizedUpdateTimer?.cancel();
      _synchronizedUpdateTimer = null;
    } else {
      _synchronizedUpdateTimer ??= Timer(synchronizedUpdateTimeout, () {
        _synchronizedUpdateTimer = null;

        if (_isPaused == false) {
          terminal.write(_output.takeAll());
        }
      });
    }
  }

  void _onSelectionChanged() {
    final isPaused = pauseOnSelection && hasSelection;

    if (isPaused == _isPaused) {
      return;
    }

    _isPaused = isPaused;
    notifyListeners();

    if (isPaused == false) {
      _requestFlush();
    }
  }

  void _resizeProcess(int columns, int rows) {
    _resizeTimer?.cancel();

    if (_sentSize == null) {
      _sendSize(columns, rows);
      return;
    }

    _resizeTimer = Timer(resizeDelay, () => _sendSize(columns, rows));
  }

  void _sendSize(int columns, int rows) {
    final size = TerminalSizeRecord(columns: columns, rows: rows);

    if (_sentSize == size) {
      return;
    }

    _sentSize = size;
    process.resize(columns: columns, rows: rows);
  }

  void close() {
    process.kill();
    unawaited(_outputSubscription?.cancel());
    dispose();
  }

  @override
  void dispose() {
    _synchronizedUpdateTimer?.cancel();
    _resizeTimer?.cancel();
    _submitTimer?.cancel();
    inputController.dispose();
    inputFocusNode.dispose();
    viewController
      ..removeListener(_onSelectionChanged)
      ..dispose();
    scrollController.dispose();
    super.dispose();
  }
}
