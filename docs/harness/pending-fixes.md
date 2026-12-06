# Pending harness fixes

## 0001-state-and-widget-variables

Harness updated (`CLAUDE.md` → UI feature) and the known gaps refactored: the four form dialogs (`AddProjectDialog`, `NewProjectDialog`, `NewSetupDialog`, `NewGroupDialog`) are now stateless, with their form keys, text controllers and dropdown selections in `AddProjectStore`, `NewProjectStore` and `LayerFormStore`, and validation/submission in `ProjectsController` / `HarnessController`. The `tracker/` watch subscription moved from `ShellPage`, `ProjectDetailPage` and `RuleDetailPage` into their stores (`changesSubscription`), started and stopped by the controllers.

Left undone:

- **Stores are never disposed.** Routes build stores in `late final` fields and `custom_go_router` has no dispose hook, so a store's `dispose` (which now disposes text controllers and cancels the watch subscription) never runs. Pages work around it by calling `controller.stopWatchingChanges()` on dispose. A fix needs a route-level dispose hook in `custom_go_router`; ask before changing the package.
- **Scroll positions are not in stores.** The `ListView`s in the `*_success_component.dart` files have no `ScrollController`, so scroll position is lost when a detail page is rebuilt (tabs survive thanks to the shell's `IndexedStack`). Unclear whether this counts as "needed to restore the widget as the user left it"; the rule says to ask.
- **`AddProposalDialog`** pops in a post-frame callback without checking `ModalRoute.isCurrentOf(context)`, unlike the four refactored dialogs; a rebuild during the closing animation could pop twice. Not part of this proposal; left as is.
- **Not covered by tests:** `NewProjectDialog`, `NewSetupDialog` and `NewGroupDialog` (only `AddProjectDialog` and the watch start/stop in `RuleDetailController` got tests). The app was not run by hand.
