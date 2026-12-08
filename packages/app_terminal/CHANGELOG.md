## Unreleased

- Terminal dock moved in from the app: `TerminalDock`, `TerminalDockPanel`, `TerminalDockStore<T>` / `TerminalDockController<T>` (generic over the app's own `DockTab`s), `DockSectionEnum`, `TerminalSessionTab`, `TerminalResizeHandle`, `TerminalDockEmpty`, `FlutterRunControls`, `TerminalDockLabels`.
- `PtyLauncher.startShell`: the user's login shell with an optional first command.
- Input bar (`TerminalPane(showInputBar: true)`, state in `TerminalSession.inputController` / `inputFocusNode`): Enter sends the line, then Enter itself 30 ms later so TUIs don't read it as part of a paste; Shift+Enter adds a line (several lines go as one bracketed paste); ↑/↓ recall earlier inputs; Esc, and Ctrl+C on an empty box, go to the terminal. A `toolbar` slot above it takes app controls.
- Painting batched by run instead of per cell (raster time per frame on a full 200×60 screen: ~55 ms → ~6 ms). xterm's `TerminalView`, render object, painter and gesture handler are copied into `lib/src/view/xterm/` for this.

## 0.1.0

- `TerminalProcess`, `PtyTerminalProcess`, `TerminalSession`, `TerminalPane`, `SynchronizedOutputBuffer`.
- Output written once per frame; synchronized output (mode 2026) honoured; output held while text is selected.
- Fixes for xterm 4.0.0: wheel reports (68–71 → 64–67) and the missing release after a drag with mouse reporting on.
- Resize debounce, context menu, jump to bottom.
