import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart' as xterm;

import '../session/terminal_session.dart';
import 'terminal_pane_labels.dart';
import 'xterm/terminal_view.dart';

class TerminalPane extends StatelessWidget {
  const TerminalPane({
    super.key,
    required this.session,
    this.readOnly = false,
    this.autofocus = false,
    this.copyOnSelect = false,
    this.padding = const EdgeInsets.all(8),
    this.textStyle = const xterm.TerminalStyle(),
    this.theme = xterm.TerminalThemes.defaultTheme,
    this.labels = const TerminalPaneLabels(),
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
  final TerminalPaneLabels labels;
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
      builder: (context, view) => Stack(
        children: [
          Positioned.fill(child: RepaintBoundary(child: view)),
          if (session.isPaused)
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: _PausedBanner(session: session, labels: labels),
            ),
          Positioned(
            right: 16,
            bottom: 16,
            child: _JumpToBottomButton(session: session, labels: labels),
          ),
        ],
      ),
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
          _InputBar(session: session, labels: labels, autofocus: autofocus),
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.session,
    required this.labels,
    required this.autofocus,
  });

  final TerminalSession session;
  final TerminalPaneLabels labels;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: session.inputController,
                focusNode: session.inputFocusNode,
                autofocus: autofocus,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: labels.typeAndPressEnter,
                ),
              ),
            ),
            IconButton(
              tooltip: labels.send,
              onPressed: session.sendInput,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

class _PausedBanner extends StatelessWidget {
  const _PausedBanner({required this.session, required this.labels});

  final TerminalSession session;
  final TerminalPaneLabels labels;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: colorScheme.inverseSurface,
        elevation: 2,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pause_circle_outline,
                size: 16,
                color: colorScheme.onInverseSurface,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labels.outputPausedWhileSelecting,
                  style: TextStyle(color: colorScheme.onInverseSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () async {
                  await session.copySelection();
                  session.clearSelection();
                },
                child: Text(labels.copy),
              ),
              TextButton(
                onPressed: session.clearSelection,
                child: Text(labels.resume),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JumpToBottomButton extends StatelessWidget {
  const _JumpToBottomButton({required this.session, required this.labels});

  final TerminalSession session;
  final TerminalPaneLabels labels;

  @override
  Widget build(BuildContext context) {
    final scrollController = session.scrollController;

    return ListenableBuilder(
      listenable: scrollController,
      builder: (context, child) {
        final isScrolledUp =
            scrollController.hasClients &&
            scrollController.position.hasContentDimensions &&
            !session.terminal.isUsingAltBuffer &&
            scrollController.position.maxScrollExtent -
                    scrollController.position.pixels >
                48;

        if (!isScrolledUp) {
          return const SizedBox.shrink();
        }

        return FloatingActionButton.small(
          tooltip: labels.jumpToBottom,
          onPressed: session.scrollToBottom,
          child: const Icon(Icons.vertical_align_bottom),
        );
      },
    );
  }
}

class _CopyIntent extends Intent {
  const _CopyIntent();
}
