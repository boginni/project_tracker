# CLAUDE.md

Rules for this repository. Setup and features: `README.md`. Where things live (datasources, the agent adapter, the drawer, the agents page): `docs/code-map.md`; read the part you need, and update it when you move or add a piece it lists.

## Two jobs in this repository

This repo is the **harness steward** for the user's other projects, which share one Claude Code harness (CLAUDE.md, `.claude/`, lints) cloned from `app_template`. You do one of two things here; tell which from the request:

1. **Steward the harness.** The user works on a proposal, asks about the projects ("sync gamerpg", "are the harnesses still in line?", "refactor what the last sync found"), or states a principle ("enums always end with Enum", "drop the enum principle"). Use `harness-proposal` (proposals: stored, refined, applied to the main harness), `harness-sync` (merging projects with their layers, sync runs that check the code against its CLAUDE.md, refactors from a sync, new projects) or `harness-principle` (principles: only recorded in `tracker/principles/`; they are in development, not part of the harness, and nothing else reads or cites them yet). You only *point out* code refactors unless a refactor is asked for. Everything is recorded in `tracker/` (format: `tracker/README.md`).
2. **Change this app** (the Flutter app: harness dashboard and daily agent cockpit). Then the rules below apply.

A convention stated about "my projects", "always", "from now on" or "everywhere" is job 1. If it could be either, ask.

**Harness layers** (at most three): *setup* (a template project such as `app_template`; its `CLAUDE.md` is the main harness and new projects are copied from it) → *group* (`tracker/groups/<id>/`, a layer shared by related projects, e.g. `music`) → *project*. Format: `tracker/README.md`.

**Group sessions.** If you were started inside `tracker/groups/<id>/` with member projects attached (`--add-dir`), you are in a group session, not working on this app: the user wants cross-project work (e.g. extracting a feature into a shared package). Follow that folder's `CLAUDE.md` and each member's own CLAUDE.md inside that member; the two jobs above apply only if the user asks for them.

## Project

**Project Tracker** is a Linux and macOS desktop app for one developer: the daily cockpit for the tracked projects. The agents page with open projects and groups, chats with coding agents, run options, git across projects, each project's harness files and lineage, WakaTime. IDE features (browsing a project's files, a code editor) will come here gradually. It reads and writes `tracker/`; agents do the harness work. It polls `tracker/` and the harness files and refreshes on its own.

The features not in daily use (workspaces and stories, the harness tree, features map, principles and alignment checks, proposals, syncs, versions, color schemes) were moved to `../sandbox`, a tracked project that reads this repo's `tracker/`. They are worked on there and brought back when they are ready. Don't rebuild them here unless asked; their `tracker/` formats stay documented in `tracker/README.md`, because the skills here still write them.

It follows the template: Clean Architecture (`domain` / `external` / `ui`) plus a Dart workspace in `packages/`.

Domain vocabulary is **English** (details and entities in `docs/code-map.md`):
- *tracked project*; *harness*: the files that steer the agent (`CLAUDE.md`, `AGENTS.md`, `.claude/**`, `analysis_options.yaml`, `packages/*/CLAUDE.md`); *tracker*: the `tracker/` ledger.
- *setup* (`HarnessSetupEntity`), *group* (`ProjectGroupEntity`), *lineage* (a project's setup and group, and how many *versions behind*), *version* (a commit in `harness_history/`).
- *principle*, *proposal*, *sync* and *guide* (what a sync judges a project against, its own harness only): the harness workflow of job 1, run by the skills; their pages are in `../sandbox`.
- *agent run*: a session the app started with a task; *preview*, *base comparison*, *activity* and *task*.
- *chat*: a conversation with a coding agent rendered as widgets (`feature_agent`, agent-neutral); *agents drawer*: the side dock (classes `TerminalDock*`); *open project* / *open group*: a card kept on the agents page; *run option*: a saved way to run a project (a *group* run option runs several together); *locked project*: one the projects page won't select.
- *setting*: a value in the settings dialog; *library* and *feature*: a project whose packages others use, and one of those packages.

Name new identifiers in the language of their neighbours.

## Existing code is the standard, read with context

The hand-written base (`ui/app`, `ui/shell`, `ui/projects`, `ui/project_detail`, `ui/group_detail`, `ui/splash`, `domain`, `external`, and `packages/`) is the reference.
- Known gaps, to fix when asked (don't copy them): stores are never disposed (routes have no dispose hook), so the controllers and subscriptions they own live as long as the route object; pages stop the `tracker/` watch themselves through the controller (`stopWatchingChanges`) on dispose.
- **The agents drawer is app-wide, not a screen.** `AppWidget` inserts it once as an `OverlayEntry` in the root navigator's overlay, above the pages: **never wrap the router output or a page in the dock**. Pages share the window through `TerminalDockRoute` (the `ShellRoute` around every route in `AppRoutes`, so new routes go inside it), which only pads them by `TerminalDockStore.reservedWidthListenable`. Dialogs and menus open below it, so menus inside the dock use `MenuAnchor`, not `showMenu`. The dock is generic and lives in `packages/app_terminal`; `ui/terminal` keeps only the app glue. Only that package imports `xterm` and `flutter_pty`; it is the one place outside `external/` that touches processes (`PtyDatasource`), because it is built to be reused.
- When a pattern conflicts with these rules or doesn't fit the need, point it out instead of quietly repeating or diverging from it.
- **Making later refactoring easy is the goal.** When it's unclear how something will scale, build it to come apart easily: small pieces, constructor-injected dependencies, nothing tangled with other features.
- Don't start unrequested refactors. Suggest them and let the user decide.

## Commands

```bash
flutter pub get
flutter analyze                   # clean
dart analyze                      # also runs architecture_lints
flutter test                      # all pass
flutter test integration_test -d linux   # real PTY (native lib only loads in a Linux build)
flutter test --update-goldens
flutter run -d linux --dart-define-from-file=.env
cd packages/app_l10n && flutter gen-l10n
cd packages/app_assets && dart run scripts/generate_sources.dart
```

Verify with `dart analyze` (`flutter analyze` leaves out `architecture_lints`) and the tests; say when a change isn't exercised by tests.

## Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception: `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/` or `ui/`.
- `external` implements domain contracts and is the only layer touching SDKs and I/O (file system, `git` processes, platform channels…). Static/singleton SDK calls go behind a class.
- Constructor parameters are interface types, never `*Impl`.

## Platform

**Linux and macOS desktop**: the app reads local folders and runs `git`. The template's `android/`, `ios/` and `icons/` are unused leftovers.
- What differs per platform is decided in `external/` datasources: opening folders, files, terminals and Android Studio (`DesktopDatasource`), the install scripts (`ProjectInstallDatasource`: `tool/install_linux_app.sh` or `tool/install_macos_app.sh`, and a project's own `install_linux.sh` / `install_macos.sh`). The PTY shell falls back to `/bin/zsh` on macOS.
- An app opened from the macOS Finder gets launchd's bare `PATH` and starts in `/`: `macos/Runner/MainFlutterWindow.swift` copies the login shell's `PATH` in before Dart starts, and folders in `.env` may start with `~/` (`HomePathDatasource`).
- `dart:io` and platform-specific code are allowed **only inside `external/` datasources**; platform checks and `dart:io` types never leak into `domain` or `ui`.
- **File I/O is async only:** no `*Sync` calls (`readAsStringSync`, `existsSync`, `listSync`, `openSync`…), even inside an isolate. The `avoid_slow_async_io` lint is off on purpose.

## Workspace packages (`packages/`)

Each package is built to be **exported to another project as is**.

| Package | Holds | Depends on |
| --- | --- | --- |
| `app_l10n` | Strings (`.arb`) and `context.l10n` | — |
| `app_assets` | Images, fonts and other assets | — |
| `app_design_system` | Design-system widgets | `app_assets` |
| `app_terminal` | Embedded terminals: PTY process and shell, `TerminalSession`, `TerminalPaneView`, and the side dock (`TerminalDockOverlayView` with its store and controller) (over `xterm` and `flutter_pty`) | — |
| `markdown_diff` | Side-by-side markdown diff: a Myers line differ, folded unchanged lines, rendered or source view (`MarkdownSplitDiffView`, `MarkdownDiffStore`) | — |

- A package never imports the app (`package:app_template/...`, renamed per project) or another package's `lib/src`. Edges only along the table; keep the graph shallow and acyclic and justify new edges.
- Each package is complete: own `pubspec.yaml` (`resolution: workspace`), `README.md`, `CHANGELOG.md`, barrel file `lib/<package>.dart`, and code generation run from inside it. Only `app_terminal` and `markdown_diff` have a `CHANGELOG.md` so far; add one when touching the others.
- Packages shared across projects live in `../support_lib` and `../feature_lib` and are used by path (the list is in `docs/code-map.md`). Don't change them from here: each repository has its own `CLAUDE.md`. Account sign-in routes in `ui/auth/` are copied from `../feature_lib/lib/src/ui/auth/`.
- Reusable-outside-the-app things (strings, assets, generic widgets, infrastructure) belong in packages; app business logic stays in `lib/`.
- Use the packages: UI text goes in **both** `packages/app_l10n/lib/src/l10n/intl_en.arb` and `intl_pt.arb` via `context.l10n.<key>` (no hard-coded strings); assets go in `app_assets`, not the app `pubspec.yaml`; prefer design-system components and theme values over inline ones.
- **Strings (l10n):**
  - Name each key after its English text, written out literally in snake_case (`url_cannot_be_empty`, `sent_url_is_invalid`). "Could not load saved items" → `could_not_load_saved_items`, not `library_load_error`. Prefixed keys (`home_*`, `*_label`, `delete_item_title`) are legacy style; never copy them.
  - Use `x`, `y`, `z`, `w` for variables, in that order, both in the key and in the placeholder: "Page {x}" → `page_x`; "{x} of {y} items" → `x_of_y_items`.
  - For long texts, keep the key literal but shorten it: keep the words that identify the text and drop filler. Add a suffix such as `_title` or `_message` only when the same text needs two keys.
  - **Automate it:** the agent may move any hard-coded UI string in its own diff into both `.arb` files and run `flutter gen-l10n` without asking.
- Don't extract new packages unasked. Suggest it when it clearly fits.

## Required patterns

### Repository chain
```
domain/repositories/x_repository.dart       abstract interface class XRepository { Future<Result<T>> ... }
external/datasources/x_datasource.dart      class XDatasource { Future<T> ... }   // throws
external/repositories/x_repository_impl.dart  try { return Result.success(await datasource.m()); } catch (e, s) { return Result.failureFromCatch(e, s); }
```
- Entities and params live in `domain/dto/entities` and `domain/dto/params`; JSON parsing lives in `external/dto/models` (`XModel` → `XEntity`).
- **Datasources are the backend:** all I/O (HTTP, files, local storage, SDKs) happens there and nowhere else.
- **Repositories own business logic and composition** and may combine many datasources into one object.
- When a controller combines several repositories to build one thing, weigh (case by case) a single repository returning the finished object.
- New failures extend `Failure` and set `isFatal`: domain ones in `domain/failures/` (`tracker_failures.dart`).
- **Never block the UI thread.** Every page load and poll that reads or parses files or runs `git` runs in an isolate, owned by its datasource through `IsolateDatasource` (tests pass an inline one). Isolate datasources hold only plain datasources, never the `AgentAdapter`'s stateful sessions or usage.
- **One place decides each thing**: one datasource nests setups, groups and projects (`HarnessTreeDatasource`), one format finds libraries (`FeatureMapFormat`), one turns a run option into a command (`RunOptionCommandFormat`).
- **The coding agent comes from `feature_agent`**: one `AgentAdapter` (lazy singleton in `AppDependencies`, built by `feature_agent_claude`). Nothing in the app names Claude outside that registration and the harness file names; another agent is another `feature_agent_<provider>` package registered there. Code that needs an optional part (`sessions`, `usage`) takes the adapter and copes with null.
- `tracker/` and `harness_history/` are a contract shared with the skills in `.claude/skills/` and `tool/harness_history.dart` (the CLI the skills use to commit versions and mark projects synced): when you change their shape, update `tracker/README.md`, the models in `external/dto/models`, the CLI and both skills together.

### UI feature
Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`, `components/` (reference: `ui/project_detail`, `ui/group_detail`; `ui/agents`, `ui/projects` and `ui/wakatime` are tabs built by the shell route, so they have no route of their own).
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`ProjectsStore`, `ProjectDetailStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, paired with its own component (`projects_<state>_component.dart`): `initial`, `loading`, `empty`, `success`, `failure`; no others. A deleted project or principle leaves its page `empty`, and the page closes. Data lives only in the state where it exists (`success(List<ProjectOverviewEntity> projects)`), so nothing is `late` or nullable waiting for a load: "projects is null" can't happen. Never split one screen into several states that build the same component with small changes (`ready` / `submitting`, `editing`, `loadingMore`): that difference is data inside the state (`NewProjectStoreState.success(tree, isSubmitting: true)`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`), the page before the controller has acted: a blank frame on a page that loads on open. Only the controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style fields with `notifyListeners`, without the package) for what exists whatever the state is: the selected tab, a filter, form controllers (`ProjectsStore.selection`, `ProjectsStore.collapsedSections`, `NewProjectStore.parent`). A value that only exists once loaded goes in its state instead. A page or dialog with a single screen has fields only, no sealed state (`AddProjectStore`: `isSubmitting`, `failure`, and a done field the dialog pops on; `ShellStore`, `BroadcastStore`): don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears. A page with nothing to hold has no store (`SplashPage`).
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, widgets): they only assign fields and create the objects the class owns in field initializers (a store's `TextEditingController`, `TerminalSession.terminal`). No loading, I/O, subscriptions, listeners, `init()` calls, computation or branching; that starts in an explicit method (`controller.init()`, called by the page after the first frame; `TerminalSession.start`) or a getter.
- **The store holds all state** that affects what the user sees or submits: data, form values, selections, tabs, filters, toggles, expanded items, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, form keys…) or subscription needed to restore the widget as the user left it. Judge by effect, not by type: "it's only a controller" is no reason to keep it in a widget. The store creates and disposes those controllers; **pages and components keep no variables of their own** (reference: `AddProjectStore` + `AddProjectDialog`, `RunOptionsEditorStore`).
- That is what makes a widget 100% recoverable: it can be disposed and rebuilt any number of times and come back exactly as it was (typed text, selection, scroll position), because the store outlives it. Keep the store as high as the state must survive (the route, or the shell for state shared across tabs).
- **A small widget may keep a controller that only animates what the store already says.** An expand button's `AnimationController` can live in the button, as long as `isExpanded` is in the store. Pages never use this exception.
- **Per-item state goes in nested stores.** The agents page holds one `OpenProjectStore` per card, each with its own menus and git counts, and its controller too when that matters. Don't stretch the small-widget exception to cover per-item state.
- Submitting is the controller's job: it calls `store.formKey.currentState?.validate()`, reads the store's controllers and selections, and resets them when a form opens (`ProjectCreationController.addProject`, `startAddingProject`). Widgets only supply `validator` callbacks (they need `context.l10n`) and call back with no arguments.
- When unsure whether something belongs in the store, ask.
- **Controllers are `const`, stateless plain classes** (`ProjectsController`): only `final` injected dependencies (repositories positional, stores as `required` named, child controllers). No mutable fields, `late`, caches, flags, timers or subscriptions of their own: those live in the store (e.g. the `tracker/` watch subscription, started by `startWatchingChanges` and kept in `store.changesSubscription`). They set the store's state, form fields and subscriptions and nothing else UI-related.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();` (a field-only store: `store.failure = result.failure;`). Never swallow errors; the global handler reports them.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`): one component per state, one state per component.
- **Opening a page never builds everything at once.** The page shows its light `initial` / `loading` frame first and loads off the UI thread. Long content goes in lazy slivers (`CustomScrollView`, `SliverList.builder`), never a long `Column`: diffs line by line (`SliverCodeDiffWidget`), and `MarkdownSplitDiffView` diffs in an isolate. Shell tabs are built and loaded the first time they're opened (`ShellStore.openedTabs`), and only opened tabs refresh on changes. The agents page is the first page; tabs other than agents and projects sit behind *others*. Images built from bytes use `BytesImage`, so unchanged bytes aren't decoded again.
- Widgets for one feature go in its `components/`; design-system ones in `packages/app_design_system`.
- Naming: `XComponent` is a page section owned by that page (`ProjectHeaderComponent`); `XWidget` is a small reusable piece. Role suffixes `_dialog`, `_tile`, `_modal`, `_builder` stay.

### Routing
Every screen must open from a URL alone, like a web app.
- Inputs are primitives in path/query params. Never feed a screen objects via `extra`, constructors or globals. Detail screens take an **id** and load in their controller.
- `getRouteFromParams` rebuilds the full route from params only. Params are nullable and parsed leniently (`int.tryParse(params['id'] ?? '')`).
- **Expect missing or invalid params.** `hasValidParams` is never called by the router, so every screen that takes params must cope: the controller sets a failure state with `InvalidRouteParamsFailure`, and the page gives it its own text.
- Each feature has `XRouteConfig extends AppRouteConfig` (static `basePath`, `hasValidParams`, `getRouteFromParams`) and `XRoute extends AppRoute` (`toPath`, `toScreen`), registered in `ui/app/app_routes.dart`. The route builds the stores and controllers (`ShellRoute`, `ProjectDetailRoute`). Ids here are the project name and the group id (`/project?name=music_lib`, `/group?id=music`, `/shell?tab=wakatime`).
- Navigate with typed routes (`context.goToRoute(XRoute(...))`, `context.pushRoute(...)`), never raw paths.

### Dependency injection
- Register datasources and repositories in `AppDependencies._registerAll` as `registerFactory<Interface>(() => Impl(i.get(), ...))`. Never controllers or stores; routes build those, and `main.dart` the app-wide ones.
- Debug/mock variants are chosen at registration by an `EnvironmentSettings` flag, never `if (mock)` inside production classes.
- **Scoped containers:** a route group can own a `GetIt.asNewInstance()` container (`ui/shell/shell_dependencies.dart`) for things shared only within it. New contexts with shared state get `<context>_dependencies.dart` next to their routes file.
- **Locator-resolved dependencies are positional, interface-typed params** in every layer: `ProjectRepositoryImpl(i.get(), i.get())`, `GroupDetailController(AppDependencies.get(), AppDependencies.get(), AppDependencies.get(), id: id, store: store)`. Everything the caller builds or chooses (stores, child controllers, `appController`, route params) is `required` named.
- **Only routes use a service locator.** Exceptions: the containers' own registration and bootstrap in `main.dart`. Deeper dependencies are passed through constructors from the route.

### MCP server
- `bin/project_tracker_mcp.dart` (README, "MCP server") is built on `feature_mcp` and composed by hand in `lib/src/mcp/`, one `McpToolController` per tool, over domain repositories only. Nothing in it imports Flutter; it only reads, apart from its activity log.
- Its page (`ui/mcp/`) is `feature_mcp_components`' page with the app's strings. Change the page in `feature_lib`, not here.

### Settings
- Saved settings (theme, language and the app's own) go through `feature_settings` (`../feature_lib/packages/`, see its `README.md`): typed values, defaults, saving and changes as streams. Don't write a settings store, repository or storage by hand.
- The app declares its own in one `SettingsPlugin` (`ProjectTrackerSettings`, in `domain/settings/`). To add one, declare it there and list it in `settings`; read it with `settings.get(...)`, change it with `settings.set(...)`, and react to it with `settings.watch(...)`.
- Settings are saved in `tracker/settings.json`, shared between machines; those in `ProjectTrackerSettings.machineSettings` (the folders and the secrets key file) stay on this machine (`AppSettingsDatasource`).
- There is one `Settings`, a singleton in `AppDependencies`, loaded in `main.dart` before the first frame. `AppWidget` saves what waits before the app closes.
- Settings open in a dialog, not a route: the app's own `AppSettingsDialog` (`ui/settings`), shown by the shell and built from `feature_settings_components`: rows, groups and layouts that take values and callbacks and know nothing about `feature_settings`. Use its rows before writing one; when one is missing, suggest adding it there.

### Git
- Git on the projects goes through `feature_git` (`../feature_lib/packages/`, see its `README.md`): `GitOperationsRepository` for many projects at once, `GitDatasource` inside this app's own datasources, and its entities (`FileDiffEntity`, `WorkingTreeEntity`…) everywhere. Don't run `git` by hand for what it covers. Only the harness's own history and file states (`HarnessHistoryDatasource`, `HarnessDatasource`), the template's `git init`, the upstream's commits not pulled yet (`IncomingCommitsDatasource`) and remote URLs and clones (`GitRemoteDatasource`), until `feature_git` has them, stay here.
- It is pure Dart, so `tool/harness_history.dart` can use it. Never import `feature_git_components` (Flutter) outside `ui`.
- The projects page and its selection bar are the app's own, built from `feature_git_components` with the app's strings (`ui/git/app_git_texts.dart`); the package's ready page `GitRepositoriesView` isn't used.

### Configuration
- Compile-time only, via `EnvironmentSettings` (`lib/src/domain/environment_settings.dart`, `String/bool.fromEnvironment`) fed by `--dart-define-from-file=.env`. New keys go in `.env` and `example.env`. Folder keys may start with `~/`.
- The `tracker/` and projects folders are settings, not keys (Settings > Folders; defaults found by `AppFoldersDatasource`). They are resolved once at start (`AppDependencies.loadFolders`) into `AppFoldersEntity`.
- Keys: `ANDROID_STUDIO_COMMAND` (default `android-studio`), `HARNESS_HISTORY_DIRECTORY` (defaults to `harness_history` next to `tracker/`), `CLAUDE_DIRECTORY` (defaults to `~/.claude`), `IS_PRODUCTION`, and for the account `FIREBASE_API_KEY` and `FIREBASE_PROJECT_ID` (both empty: the offline sandbox sign-in), `AUTH_EMULATOR_HOST`, `FIRESTORE_EMULATOR_HOST`.

### Tests
- Mirror `lib/` under `test/src/`. Name tests `given ... when ... then ...`.
- Widget tests inject fake repositories and stores (`mocktail`); no real backend.
- Visual checks may render scratch goldens outside the repo; don't commit new goldens unasked.

## Code style

- `dart analyze` also runs `architecture_lints` (`../support_lib`, its README lists every rule); new code follows them. Known leftovers: the copied files in `packages/app_terminal/lib/src/view/xterm/`, and class names the lints have no suffix for (`TerminalSession`, `TerminalProcess`, `DockTab`, `AgentChatChannel`…).
- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **No comments**, except `// BUG:`, `// TODO:` and `// REFACTOR:`, and `///` before a declaration for something truly non-obvious (a quirk, a measured threshold, a workaround).
- Enum types end with `Enum` and live in a file named after them: `RunOptionKindEnum` in `run_option_kind_enum.dart` (values stay plain: `RunOptionKindEnum.flutter`). Generated code is exempt.
- Small single-purpose classes; split rather than grow. Prefer `const` constructors and immutable state.

## Coupling and duplication

A guide, not a rule: don't duplicate or extract by reflex. Validated code (a page, a datasource, a feature folder) should be liftable and copyable with little untangling.
- **Duplicate rather than tie together.** When two segments need the same few lines, copying is often better than a shared helper both now depend on.
- **Extract only with a real purpose:** a meaningful named operation, hidden complexity, or a true single point of change.
- **No webs of calls:** no features reaching into each other's controllers, stores or components. Dependencies flow one way, through constructors. Navigating to another feature's route is fine. Example of copying on purpose: `OpenInAgentsButtonWidget` (project page) and `GroupOpenButtonWidget` (group page) are twins, each owned by its feature.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`, routing, design system, API formats) in a domain contract or a package, never via a helper borrowed from another feature.

## Domain-specific rules

- The app edits a tracked project's files only when the user asks, from its UI: **Apply** on a harness preview Claude wrote, **Fetch** / **Commit** / **Push** (after a review of what is sent, never by force), and its **Git remotes** (added, edited or removed in their dialog) and **Pull secrets** (writes the account's secrets into `secrets/` and where each belongs). Otherwise only Claude edits them, through the skills, and Claude never commits there unless the user starts a commit agent.
- What agents write in `tracker/` (previews, agent sessions, chat records) is read leniently: unknown values read as a safe default, missing fields as empty, so a half-written file never crashes the app.

## Don't touch without asking

- `.env` and any secrets or signing files (`key.properties`, `*.jks`).
- Version in `pubspec.yaml`.
- `tracker/` content outside the skills' procedures (don't clean up, renumber or delete principles, proposals or syncs unless asked).
- Other projects' code: only their harness files change, via the skills.

## Git

- The history still carries the template's commits; start fresh (`rm -rf .git && git init`) only if the user asks.
- **Commit only when the current request asks for it.**
