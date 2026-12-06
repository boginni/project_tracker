# Pending harness fixes

## 0001-state-and-widget-variables

Harness updated (`CLAUDE.md` → UI feature) and the known gaps refactored: the four form dialogs (`AddProjectDialog`, `NewProjectDialog`, `NewSetupDialog`, `NewGroupDialog`) are now stateless, with their form keys, text controllers and dropdown selections in `AddProjectStore`, `NewProjectStore` and `LayerFormStore`, and validation/submission in `ProjectsController` / `HarnessController`. The `tracker/` watch subscription moved from `ShellPage`, `ProjectDetailPage` and `RuleDetailPage` into their stores (`changesSubscription`), started and stopped by the controllers.

Left undone:

- **Stores are never disposed.** Routes build stores in `late final` fields and `custom_go_router` has no dispose hook, so a store's `dispose` (which now disposes text controllers and cancels the watch subscription) never runs. Pages work around it by calling `controller.stopWatchingChanges()` on dispose. A fix needs a route-level dispose hook in `custom_go_router`; ask before changing the package.
- **Scroll positions are not in stores.** The `ListView`s in the `*_success_component.dart` files have no `ScrollController`, so scroll position is lost when a detail page is rebuilt (tabs survive thanks to the shell's `IndexedStack`). Unclear whether this counts as "needed to restore the widget as the user left it"; the rule says to ask.
- **`AddProposalDialog`** pops in a post-frame callback without checking `ModalRoute.isCurrentOf(context)`, unlike the four refactored dialogs; a rebuild during the closing animation could pop twice. Not part of this proposal; left as is.
- **Not covered by tests:** `NewProjectDialog`, `NewSetupDialog` and `NewGroupDialog` (only `AddProjectDialog` and the watch start/stop in `RuleDetailController` got tests). The app was not run by hand.

## 0002-store-states-and-constructors

Harness updated (`CLAUDE.md` → UI feature: a state is a screen, stores start in `initial`, plain fields next to states or instead of them on single-screen pages, constructors run no logic; `XPage` bullet now says one component per state and one state per component). Refactored:

- **Form stores → fields only** (single-screen dialogs): `AddProjectStore`, `LayerFormStore`, `AddProposalStore` and `CommitStore` lost their `idle` / `loading` / `failure` / `success` states (all built the same dialog) and now hold `isSubmitting`, `failure` and a done field (`isAdded`, `isCreated`, `addedProposalId`) next to their form controllers. Their dialogs use `ListenableBuilder`.
- **`NewProjectStore`** started in `loading` and had `ready` / `submitting` / `created` building the same form. Now `initial` → `loading` → `success(tree, isSubmitting, submitFailure, createdProjectName)` / `failure`; a failed tree load now shows its error instead of spinning forever.
- **`SplashStore`** (started in `loading`, one state, one screen) removed; `SplashController` only holds `AppController`.
- **Constructors:** `TerminalSession` wired the terminal, subscribed to the process output and the exit code in its constructor; that moved to `TerminalSession.start(onExit:)`, called by `TerminalController.openSession`. `ClaudeDatasource` branched on the environment in its initializer list; it now stores `configuredDirectory` and resolves `claudeDirectory` in a getter.

Left undone:

- **`fromJson` / `fromEntity` factories** in `external/dto/models` (and `Result.failureFromCatch` in `error_handler_with_result`) parse and branch inside factory constructors. Read literally, "constructors run no logic, in any class" covers them; they are the usual parsing idiom, so they were left as is. Decide whether they are an exception (and say so in `CLAUDE.md`) or should become static `parse` functions like `ClaudeSessionModel.fromJson`.
- **`ProjectDetailStoreState.removed`** builds the same `Offstage` as `initial` (it only exists so the page navigates away). Under "two states that build the same component are one state" it could become a field (`isRemoved`) or an event; left as is because the page reacts to it differently.
- **Pages still build `initial` / `loading` inline** (`Offstage`, `CircularProgressIndicator`) rather than in `<feature>_<state>_component.dart` files; existing pattern, not changed.
- **`SplashPage`** runs `appController.init()` and navigation itself rather than through `SplashController.init()`; not part of this proposal.
- **Not covered by tests:** the new `NewProjectStore` states and `NewProjectDialog`, `TerminalSession.start`, the other field-only dialogs (only `AddProjectDialog` has tests, updated). The integration test (`integration_test/`, real PTY) doesn't use `TerminalSession` and was not run. The app was not run by hand.
