## Unreleased

- With no `SHELL` set, the shell is `/bin/zsh` on macOS (still `/bin/bash` elsewhere).
- The open tab's back bar follows its title when the tab is a `Listenable` that changes it (a renamed chat).
- **Breaking:** the agents section has no tab strip. With nothing open it lists a card per tab (`tabCardBuilder`, now required) and per session (`TerminalSessionCardWidget`), and the app can wrap that list (`overviewBuilder`). An open tab or session sits under `TerminalDockBackBarWidget` (back to the cards, close). Closing the open one goes back to the cards (`showAgents` does it on demand); runs keep their tabs (`TerminalDockRunsView`). `addTab(tab, isShown: false)` lists a tab without opening it. `TerminalDockOverlayView.tabIcon` is gone. New labels: `backToAgents`, `close`, `running`.
- **Breaking:** `TerminalDockView`, which wrapped the app, is gone. `TerminalDockOverlayView` replaces it: it goes in an `OverlayEntry` above the pages, and the app sets the toggle shortcut itself. `TerminalDockSpaceView`, around the pages, leaves the dock its room: they are laid out once when it opens, closes or is done being resized (`TerminalDockStore.reservedWidthListenable`), and keep at least `minPageWidth`.
- Dragging the dock's edge rebuilds only its width (`TerminalDockStore.panelWidthListenable`); the store no longer notifies for it.
- The terminal's right-click menu is a `MenuAnchor`, so it opens above the dock and needs no `Navigator`.
- The dock's header wraps when the panel is narrow instead of overflowing.
- **Breaking:** names follow `architecture_lints`: `TerminalDockLabels` → `TerminalDockLabelsEntity`, `TerminalPaneLabels` → `TerminalPaneLabelsEntity`, `FlutterRunControls` → `FlutterRunControlsComponent`, `TerminalDockEmpty` → `TerminalDockEmptyComponent`, `TerminalDockPanel` → `TerminalDockPanelView`, `TerminalResizeHandle` → `TerminalResizeHandleWidget`, `TerminalSessionTab` → `TerminalSessionTabWidget`, `TerminalPane` → `TerminalPaneView`, `TerminalDock` → `TerminalDockView`, `PtyLauncher` → `PtyDatasource`.
- The dock's section picker and tab strip are widgets of their own (`TerminalDockSectionField`, `TerminalDockTabsView`).
- `TerminalSessionTab` is at most `maxWidth` wide (220 by default): a long title ends in an ellipsis, and the full title shows on hover.
- Closing a session sends SIGHUP instead of SIGTERM: an interactive shell ignores SIGTERM, so the shell and whatever ran in it (a Claude agent) kept running after their tab closed.
- Terminal dock moved in from the app: `TerminalDock`, `TerminalDockPanel`, `TerminalDockStore<T>` / `TerminalDockController<T>` (generic over the app's own `DockTab`s), `DockSectionEnum`, `TerminalSessionTab`, `TerminalResizeHandle`, `TerminalDockEmpty`, `FlutterRunControls`, `TerminalDockLabels`.
- `PtyLauncher.startShell`: the user's login shell with an optional first command.
- Input bar (`TerminalPane(showInputBar: true)`, state in `TerminalSession.inputController` / `inputFocusNode`): Enter sends the line, then Enter itself 30 ms later so TUIs don't read it as part of a paste; Shift+Enter adds a line (several lines go as one bracketed paste); ↑/↓ recall earlier inputs; Esc, and Ctrl+C on an empty box, go to the terminal. A `toolbar` slot above it takes app controls.
- Painting batched by run instead of per cell (raster time per frame on a full 200×60 screen: ~55 ms → ~6 ms). xterm's `TerminalView`, render object, painter and gesture handler are copied into `lib/src/view/xterm/` for this.

## 0.1.0

- `TerminalProcess`, `PtyTerminalProcess`, `TerminalSession`, `TerminalPane`, `SynchronizedOutputBuffer`.
- Output written once per frame; synchronized output (mode 2026) honoured; output held while text is selected.
- Fixes for xterm 4.0.0: wheel reports (68–71 → 64–67) and the missing release after a drag with mouse reporting on.
- Resize debounce, context menu, jump to bottom.
