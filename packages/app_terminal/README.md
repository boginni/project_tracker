# app_terminal

Embedded terminals for Flutter desktop apps, on top of [`xterm`](https://pub.dev/packages/xterm) and [`flutter_pty`](https://pub.dev/packages/flutter_pty). Built to be copied into another project as is.

| Piece | What it does |
| --- | --- |
| `TerminalProcess` | The process behind a terminal (output, input, resize, exit). Fake it in tests. |
| `PtyDatasource.start` → `PtyTerminalProcess` | A real PTY (`flutter_pty`), with `TERM=xterm-256color` and truecolor. Linux, macOS and Windows; the native library only loads in a desktop build. `startShell` runs the user's `$SHELL -l` (default `/bin/bash`) and types an optional first command. |
| `TerminalSession` | One terminal: owns the xterm `Terminal`, its selection and scroll controllers and the output pipeline. A `ChangeNotifier` (it notifies when output pauses or resumes). |
| `TerminalPaneView` | The view of a session: selection, copy/paste, context menu, a banner while output is paused, a jump-to-bottom button. |
| `TerminalDockSpaceView` | Goes around the pages and keeps them out of the dock's space. It lays them out once when the dock opens, closes or is done being resized, not while its edge is dragged. |
| `TerminalDockOverlayView` | A resizable panel on the right side of the app, for an `OverlayEntry`, with two sections (`DockSectionEnum`: agents and runs). Agents show a card per tab and session until one is opened, under a bar that leads back to the cards; runs have tabs. A session added with a `runCommand` goes to runs and gets `FlutterRunControlsComponent` (hot reload, restart, DevTools, quit, run again). |
| `TerminalDockStore<T>` / `TerminalDockController<T>` | The dock's state (sessions, exit codes, sections, width, last failure) and its operations. `T` is the app's own tab type (`DockTab`: `id`, `title`), e.g. a chat: the dock lists it in agents as `tabCardBuilder`'s card and shows it through `tabBuilder`. Extend the controller to add the app's ways of opening sessions. |
| `SynchronizedOutputBuffer` | Splits output into what can be shown and what belongs to an unfinished synchronized update. |

```dart
final session = TerminalSession(
  id: '1',
  title: 'Shell',
  process: const PtyDatasource().start('/bin/bash', arguments: ['-l']),
)..start(onExit: (code) {});

TerminalPaneView(session: session, autofocus: true);

session.close(); // kills the process and disposes the session
```

A dock over the whole app. Insert it once in the root navigator's overlay, after the first frame; don't wrap the pages in it. Put `TerminalDockSpaceView` around the pages, inside that navigator (e.g. in a go_router `ShellRoute`), so they share the window with the dock. Sessions live in the store, so they survive navigation:

```dart
final controller = TerminalDockController<MyTab>(store: TerminalDockStore());

final entry = OverlayEntry(
  builder: (context) => TerminalDockOverlayView<MyTab>(
    controller: controller,
    tabBuilder: (context, tab) => MyTabView(tab),
    tabCardBuilder: (context, tab) => MyTabCard(tab),
    onCloseTab: controller.removeTab,
    actions: [IconButton(onPressed: openShell, icon: const Icon(Icons.add))],
    emptyActions: [OutlinedButton(onPressed: openShell, child: const Text('New terminal'))],
  ),
);

navigatorKey.currentState!.overlay!.insert(entry);

ShellRoute(
  builder: (context, state, child) =>
      TerminalDockSpaceView(store: controller.store, child: child),
  routes: [...],
);

controller.addSession(title: 'Shell', process: const PtyDatasource().startShell());
```

The app picks the shortcut, e.g. in `MaterialApp.shortcuts`: `VoidCallbackIntent(controller.togglePanel)`. Routes (dialogs, `showMenu`) open below the entry, so menus inside `tabBuilder` should use `MenuAnchor`.

## What it adds over a bare `TerminalView`

- **Fast painting.** xterm 4.0.0 draws every cell as its own paragraph (about 12k draw calls for a full 200×60 screen, 50–90 ms of raster time per frame, so typing lagged once a TUI filled the screen). The view in `lib/src/view/xterm/` is xterm's `TerminalView`, render object, painter and gesture handler copied (MIT, licence alongside) with one change: same-colour backgrounds are one rect and same-style printable ASCII is one paragraph per run; other characters (box drawing, CJK, emoji) are still drawn per cell so the grid stays aligned. Measured on that screen: about 6 ms per frame. When upgrading xterm, re-copy those four files and re-apply `paintLine`.
- **Input bar.** `showInputBar: true` adds a text box under the terminal, for when typing straight into the terminal is unreliable: Enter sends the line and then, 30 ms later, Enter itself (sent together, Claude Code may read the Enter as part of a paste and add a line instead of submitting); Shift+Enter adds a line, and several lines go as one bracketed paste; ↑/↓ recall earlier inputs; Esc, and Ctrl+C on an empty box, go straight to the terminal. The text and history live in the session, so switching tabs keeps them. `toolbar` puts any widget (e.g. Flutter run controls) between the terminal and the box.
- **One write per frame.** PTY chunks are buffered and written to xterm once per frame instead of once per chunk.
- **Synchronized output** (`CSI ? 2026 h` … `l`, used by Claude Code and other TUIs for every frame): the frame is shown whole once it ends, so half-drawn screens never paint. A frame that never ends is shown after 200 ms.
- **Selection that holds.** While text is selected, output is held, so a TUI redrawing in place doesn't change the text under the highlight; a banner offers Copy and Resume. Typing, pasting, clicking or clearing the selection resumes it (and so does more than 2 MB of held output).
- **Wheel in full-screen apps.** xterm 4.0.0 reports wheel buttons as 68–71 (wheel plus the Shift bit) instead of 64–67, so apps with mouse reporting (Claude Code, vim, htop) ignored or misread the wheel; the session corrects the reports.
- **No stuck mouse button.** With mouse reporting on, xterm reports the press of a drag but never its release; the pane releases it.
- **Resize debounce.** The first size is sent at once; later ones (dragging a panel edge) 80 ms after the last, so the app behind isn't flooded with redraws.
- **Recoverable view.** Selection and scroll position live in the session, so a pane can be disposed and rebuilt (tabs, navigation) and come back as it was. Show a session in one pane at a time: its scroll controller attaches to one view.
- Shortcuts: Ctrl+Shift+C / V / A (copy, paste, select all), so Ctrl+A and Ctrl+V still reach the shell. Right-click opens Copy / Paste / Select all.

Labels come in through `TerminalPaneLabelsEntity` and `TerminalDockLabelsEntity` (English defaults), so the package doesn't depend on any l10n setup.
