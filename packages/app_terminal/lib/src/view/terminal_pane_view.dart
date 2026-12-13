import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart' as xterm;

import '../session/terminal_session.dart';
import 'jump_to_bottom_button.dart';
import 'terminal_input_bar.dart';
import 'terminal_pane_labels_entity.dart';
import 'terminal_paused_widget.dart';
import 'xterm/terminal_view.dart';

class TerminalPaneView extends StatelessWidget {
  const TerminalPaneView({
    super.key,
    required this.session,
    this.readOnly = false,
    this.autofocus = false,
    this.copyOnSelect = false,
    this.padding = const EdgeInsets.all(8),
    this.textStyle = const xterm.TerminalStyle(),
    this.theme = xterm.TerminalThemes.defaultTheme,
    this.labels = const TerminalPaneLabelsEntity(),
    this.showInputBar = false,
    this.toolbar,
  });

  final TerminalSession session;
  final bool readOnly;
  final bool autofocus;
  final bool copyOnSelect;
  final EdgeInsets padding;
  final xterm.TerminalStyle textStyle;
  final xterm.TerminalTheme theme;
  final TerminalPaneLabelsEntity labels;
  final bool showInputBar;
  final Widget? toolbar;

  static final shortcuts = <ShortcutActivator, Intent>{
    const SingleActivator(LogicalKeyboardKey.keyC, control: true, shift: true):
        const _CopyIntent(),
    const SingleActivator(LogicalKeyboardKey.keyV, control: true, shift: true):
        const PasteTextIntent(SelectionChangedCause.keyboard),
    const SingleActivator(LogicalKeyboardKey.keyA, control: true, shift: true):
        const SelectAllTextIntent(SelectionChangedCause.keyboard),
  };

  void onPointerDown(BuildContext context, PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons & kSecondaryMouseButton != 0) {
      unawaited(showContextMenu(context, event.position));
    }
  }

  void onPointerUp(PointerUpEvent event) {
    scheduleMicrotask(session.releasePendingPress);

    if (copyOnSelect && session.hasSelection) {
      unawaited(session.copySelection());
    }
  }

  Future<void> showContextMenu(BuildContext context, Offset position) async {
    final action = await showMenu<VoidCallback>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      items: [
        PopupMenuItem(
          value: () => unawaited(session.copySelection()),
          enabled: session.hasSelection,
          child: Text(labels.copy),
        ),
        if (!readOnly)
          PopupMenuItem(
            value: () => unawaited(session.pasteFromClipboard()),
            child: Text(labels.paste),
          ),
        PopupMenuItem(value: session.selectAll, child: Text(labels.selectAll)),
      ],
    );

    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final view = Actions(
      actions: {
        _CopyIntent: CallbackAction<_CopyIntent>(
          onInvoke: (_) => session.copySelection(),
        ),
      },
      child: Listener(
        onPointerDown: (event) => onPointerDown(context, event),
        onPointerUp: onPointerUp,
        child: TerminalView(
          session.terminal,
          controller: session.viewController,
          scrollController: session.scrollController,
          autofocus: autofocus && !showInputBar,
          readOnly: readOnly,
          padding: padding,
          textStyle: textStyle,
          theme: theme,
          shortcuts: shortcuts,
          simulateScroll: false,
        ),
      ),
    );

    final toolbar = this.toolbar;
    final screen = ListenableBuilder(
      listenable: session,
      child: view,
      builder: (context, view) {
        return Stack(
          children: [
            Positioned.fill(child: RepaintBoundary(child: view)),
            if (session.isPaused)
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: TerminalPausedWidget(session: session, labels: labels),
              ),
            Positioned(
              right: 16,
              bottom: 16,
              child: JumpToBottomButton(session: session, labels: labels),
            ),
          ],
        );
      },
    );

    if (toolbar == null && (!showInputBar || readOnly)) {
      return screen;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: screen),
        ?toolbar,
        if (showInputBar && !readOnly)
          TerminalInputBar(
            session: session,
            labels: labels,
            autofocus: autofocus,
          ),
      ],
    );
  }
}

class _CopyIntent extends Intent {
  const _CopyIntent();
}
