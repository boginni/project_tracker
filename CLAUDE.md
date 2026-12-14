# CLAUDE.md

Rules for this repository. Architecture and setup: `README.md`.

## Two jobs in this repository

This repo is the **harness steward** for the user's other projects, which share one Claude Code harness (CLAUDE.md, `.claude/`, lints) cloned from `app_template`. You do one of two things here; tell which from the request:

1. **Steward the harness.** The user works on a proposal, asks about the projects ("sync gamerpg", "are the harnesses still in line?", "refactor what the last sync found"), or states a principle ("enums always end with Enum", "drop the enum principle"). Use `harness-proposal` (proposals: stored, refined, applied to the main harness), `harness-sync` (merging projects with their layers, sync runs that check the code against its CLAUDE.md, refactors from a sync, new projects) or `harness-principle` (principles: only recorded in `tracker/principles/`; they are in development, not part of the harness, and nothing else reads or cites them yet). You only *point out* code refactors unless a refactor is asked for. Everything is recorded in `tracker/` (format: `tracker/README.md`).
2. **Change this app** (the Flutter dashboard that monitors `tracker/` and the projects' harness files). Then the rules below apply.

A convention stated about "my projects", "always", "from now on" or "everywhere" is job 1. If it could be either, ask.

**Harness layers** (at most three): *setup* (a template project such as `app_template`; its `CLAUDE.md` is the main harness and new projects are copied from it) → *group* (`tracker/groups/<id>/`, a layer shared by related projects, e.g. `music`) → *project*. Format: `tracker/README.md`.

**Group sessions.** If you were started inside `tracker/groups/<id>/` with member projects attached (`--add-dir`), you are in a group session, not working on this app: the user wants cross-project work (e.g. extracting a feature into a shared package). Follow that folder's `CLAUDE.md` and each member's own CLAUDE.md inside that member; the two jobs above apply only if the user asks for them.

## Project

**Project Tracker** is a Linux desktop app, for one developer, that shows the tracked projects and their harness files (what exists, when it changed, what is uncommitted), the principles the main CLAUDE.md is built on (managed in the app, and used to test the main CLAUDE.md in alignment checks), the proposals that change the harness (written and refined in the app), and syncs: checks of each project's code against its CLAUDE.md, report only or check-and-fix, with verdicts, deviations and refactors to start later. It only reads and writes `tracker/`; Claude in the terminal does the actual harness work. The app polls `tracker/` and the harness files and refreshes on its own.

It follows the template: Clean Architecture (`domain` / `external` / `ui`) plus a Dart workspace in `packages/`.

Domain vocabulary is **English**: *tracked project*, *harness* (the files that steer Claude: `CLAUDE.md`, `AGENTS.md`, `.claude/**`, `analysis_options.yaml`, `packages/*/CLAUDE.md`), *principle* (`HarnessPrincipleEntity`, `tracker/principles/<id>/principle.json`: an idea the main CLAUDE.md is built on, why it exists and where CLAUDE.md reflects it; `active` or `inactive` while under analysis; sorted into a *principle group* (`PrincipleGroupEntity`, `tracker/principles/groups.json`) and weighted by an *importance* (0–100, labelled by `PrincipleImportanceEnum`); written by `tracker/principles/WRITING.md`, with *exceptions*; an agent can suggest a rewrite (`PrincipleSuggestionEntity`, `suggestion.json`) the user applies or discards; only the *alignment check* reads principles), *alignment check* (`AlignmentRunEntity` / `AlignmentDetailEntity`, `tracker/alignments/<id>/`: the main CLAUDE.md tested against each active principle like a unit test, one *verdict* each (`AlignmentVerdictEnum`: aligned, weak, missing, confusing, misguided), report only, following `tracker/alignments/PROCEDURE.md`), *agent brief* (`AgentBriefEntity`: everything an unattended agent gets: start folder, attached folders, files, instructions; shown to the user before it starts), *setup* (`HarnessSetupEntity`), *group* (`ProjectGroupEntity`), *lineage* (`ProjectLineageEntity`: a project's setup and group, and how many *versions behind* it is), *version* (`HarnessVersionEntity`: a commit in `harness_history/`, the git repo mirroring every layer's and project's harness files), *refactor need* (`RefactorNeedEntity`), *proposal* (`HarnessProposalEntity`: a document explaining a harness change, `tracker/proposals/<id>/`; `draft` while it is written in the app and refined with Claude, then `open`, `applied` or `rejected`; its final shape is `tracker/proposals/TEMPLATE.md`), *sync* (`SyncRunEntity`, `tracker/syncs/<id>/`: one check of projects against their guide, in `audit` (report only) or `refactor` (check and fix) mode, with a *target* per agent, a project or a whole group; `SyncDetailEntity` adds the projects and their reports), *sync report* (`SyncReportEntity`: a project's *verdict*, *deviations* judged `fine` / `minor` / `major` with the guide line each breaks, and refactor; agents run unattended and follow `tracker/syncs/PROCEDURE.md`), *guide* (what a sync judges a project against: its own harness only; each project's CLAUDE.md stands alone and adapts the layers' rules to itself), *fix* (`ProposalFixEntity`: a proposal applied to one project, in `harness` or `refactor` mode), *workspace* (`ProjectWorkspaceEntity`: a project's goals, reminders, tasks, working tree and recent sessions, `tracker/projects/<name>/`), *task* (`ProjectTaskEntity`: work handed to a Claude agent, todo → running → to test → done), *base comparison* (`BaseComparisonEntity`: how a project's harness files differ from its setup template), *preview* (`HarnessPreviewEntity`: a harness update Claude wrote to `tracker/previews/<name>/` for the user to apply or discard), *run settings* (`RunSettingsEntity`: the default `flutter run` device, `tracker/settings.json`; a project may override it), *setting* (a value in the settings dialog: theme, language and `ProjectTrackerSettings.chatPermissionMode`, the mode new chats and Claude terminals start in, `ChatPermissionModeEnum` `ask` / `auto`; saved in `tracker/settings.json` through `TrackerSettingsDatasource`), *agent run* (a Claude session the app started with a task, rather than one the user opened; `TerminalRepositoryImpl.startAgent` gives it a session id and saves it in `tracker/agent_sessions.json`, `AgentRunFormat` recognises it, and the project page lists it apart from the user's conversations), *tracker* (the `tracker/` ledger), *library* (a tracked project whose `packages/` other projects use: one with packages and no app of its own, one that ships `feature_*` packages, or one another project depends on by path; `music_lib`, `feature_support_lib`, `feature_lib`), *feature* (`LibraryFeatureEntity`: one of a library's packages, with the projects that use it; `FeatureMapEntity` links every library's features to the projects, read from their `pubspec.yaml` path dependencies), *chat* (a conversation with a coding agent rendered as widgets: `AgentChatRepository` / `AgentChatChannel` and the sealed `ChatEventEntity`; agent-neutral, Claude is one implementation). Name new identifiers in the language of their neighbours.

## Existing code is the standard, read with context

The hand-written base (`ui/app`, `ui/shell`, `ui/projects`, `ui/project_detail`, `ui/principles`, `ui/principle_detail`, `ui/splash`, `domain`, `external`, and `packages/`) is the reference.
- Known gaps, to fix when asked (don't copy them): stores are never disposed (routes have no dispose hook), so the controllers and subscriptions they own live as long as the route object; pages stop the `tracker/` watch themselves through the controller (`stopWatchingChanges`) on dispose.
- Terminals are app-wide, not a screen. The dock lives in `packages/app_terminal` (`TerminalDockOverlayView`, `TerminalDockStore<T>`, `TerminalDockController<T>`, generic over the app's tab type `DockTab`); `ui/terminal` keeps only the app glue: `TerminalController extends TerminalDockController<AgentChatStore>` adds the ways to open things (`openClaude`, `openSession`, `openChat` / `closeChat`, through the repositories and the app's `Settings`), and `TerminalDockPage` gives the dock its l10n labels (`terminalDockLabels`), the Claude/chat buttons and `AgentChatComponent` as the tab view. `AppWidget` inserts it once as an `OverlayEntry` in the root navigator's overlay, above the pages: **never wrap the router output or a page in the dock**. The pages share the window with it through `TerminalDockRoute` (`ui/terminal`, the go_router `ShellRoute` around every route in `AppRoutes`, so new routes go inside it): its `TerminalDockSpaceView` only pads them by `TerminalDockStore.reservedWidthListenable`, which changes when the dock opens, closes or is done being resized, never while its edge is dragged. Sessions survive navigation because they live in the store, and since dialogs and menus open in the root navigator, below it, menus inside the dock use `MenuAnchor`, not `showMenu`. Ctrl+` is one of `MaterialApp`'s `shortcuts`. The `TerminalDockStore<AgentChatStore>` is built once in `main.dart` and the `TerminalController` hangs off `AppController`; routes pass it on as a child controller (`AppDependencies.get<AppController>().terminalController`). Sessions and their view also come from `app_terminal` (`TerminalSession` owns the xterm `Terminal`, its selection and scroll controllers and the output pipeline; `TerminalPaneView` shows one session, so show a session in one pane at a time); `closeSession` closes them. The dock has two sections (`DockSectionEnum`: agents and runs; a session opened with `isFlutterRun` goes to runs), each with its own tabs and selected tab; chats are its `tabs` (one `AgentChatStore` each, which implements `DockTab`). Only that package imports `xterm` and `flutter_pty` (it carries a patched copy of xterm's view and painter in `lib/src/view/xterm/`, see its README); it also holds the PTY code (`PtyDatasource`, including `startShell`), the one place outside `external/` that touches processes, because it is built to be reused (e.g. in vaibe_idea).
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

**Linux desktop** only: the app reads local folders and runs `git`. The template's `android/`, `ios/` and `icons/` are unused leftovers.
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
- Packages shared across projects live in `../feature_support_lib` and `../feature_lib` and are used by path (`error_handler_with_result`: `Result<T>` and the `Failure` hierarchy; `custom_go_router`: typed routes; `feature_settings` and `feature_settings_components`: saved settings, and the rows and layouts of their page; `feature_git` and `feature_git_components`: every git operation on the projects (status, diffs, fetch, commit, push), and the stores, controllers, dialogs and widgets over them; `feature_file_picker`, through `FolderPickerDatasource`, and `feature_custom_file_picker`, the `FilePicker` registered in DI, with `FlutterProjectIconPlugin` showing each Flutter project's icon on its folder). Don't change them from here: each repository has its own `CLAUDE.md`.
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
- Datasources here: `TrackerDatasource` (the `tracker/` JSON ledger), `HarnessDatasource` (scans a project's harness files and their git state), `TemplateDatasource` (copies a setup's template into a new project, renaming its package name in contents and paths, then `git init`), `DesktopDatasource` (Android Studio, `xdg-open`), `HarnessHistoryDatasource` (the `harness_history/` git repo: mirror, diff, commit, log), `ProjectWorkspaceDatasource` (`tracker/projects/<name>/`: goals, reminders, tasks; hidden in the UI for now), `FlutterDatasource` (`flutter devices`, whether a project is a Flutter app), `SourceStatsDatasource` (counts a project's hand-written source lines, for the sync time estimate), `ProjectIconDatasource` (a project's app icon candidates: an `icon.png` at its root first (how libraries without platform folders get one), then Linux, then Android (the icon its manifest names), macOS, iOS, web and Windows; the repository skips any icon byte-identical to the same file in another tracked project or a setup template, which is how Flutter's stock icons are recognised), `HarnessPreviewDatasource` (`tracker/previews/<name>/`), `ClaudeDatasource` (reads `~/.claude`: the live session registry `sessions/<pid>.json`, token usage and each project's recent sessions from `projects/**/*.jsonl` transcripts, incrementally, in an isolate; a lazy singleton so it keeps its read offsets) `TerminalDatasource` (starts a shell through `app_terminal`'s `PtyDatasource`), `AlignmentDatasource` (`tracker/alignments/`: runs and their results), `AgentSessionDatasource` (an unattended agent's session status from `~/.claude`: working, waiting, ended or never started, for the session id a sync target or alignment run saved when it started; also part of the `tracker/` watch fingerprint so pages refresh when an agent stops), `PubspecDatasource` (a project's root and `packages/*` `pubspec.yaml`: name, version, path dependencies), `FolderPickerDatasource` (the folder dialog, through `feature_file_picker`'s `FilePicker`, opening in the projects folder), `ClaudeCliDatasource` (the Claude Code command line and model; `TerminalRepository.startAgent` runs it in a shell, so no controller knows a command) and `ClaudeChatDatasource` (starts `claude -p` in stream-json mode, transport only, and reads a session's saved transcript so a resumed chat replays it through `ClaudeTranscriptFormat`; `ClaudeAgentChatRepositoryImpl` speaks its protocol: the `initialize` handshake, `can_use_tool` permission answers (Always allow switches the chat to auto mode), `set_permission_mode`, `interrupt`, and maps its JSON lines through `ClaudeStreamFormat`). Another agent is another datasource and `AgentChatRepository` implementation registered in DI; nothing in `domain` or `ui` names Claude. Every page load and poll that reads or parses files or runs `git` runs in an isolate, so the UI thread never blocks on it. The datasources that do it own the isolate run, through `IsolateDatasource` (`Isolate.run`; tests pass an inline one), and hold only plain datasources, never the stateful `ClaudeDatasource`: `ProjectOverviewDatasource`, `WorkspaceDetailDatasource`, `PrincipleDetailDatasource`, `AlignmentDetailDatasource`, `ProposalDetailDatasource`, `SyncDetailDatasource`, `FeatureMapDatasource`, `HarnessTreeDatasource`, `HarnessSnapshotDatasource`, `HarnessComparisonDatasource`, `TrackerFingerprintDatasource`. `external/formats` holds the pure reading and writing of text (transcripts, version logs, agent briefs), and `external/stores` what a datasource remembers between calls (`ClaudeTranscriptsStore`). Repositories compose them into finished objects (`ProjectOverviewEntity`, `ProjectDetailEntity`, `SyncDetailEntity`, `HarnessTreeEntity`); `HarnessTreeDatasource` is the single place that nests setups, groups and projects and decides how far behind a project is; `FeatureMapFormat` is the single place that decides which projects are libraries and links their features to the projects using them. `PrincipleBriefFormat` and `AlignmentBriefFormat` (`external/formats`) are the single places that write what a principle-writing or alignment agent gets, and their repositories return the brief before anything starts (`planWritingImprovement`, `planAlignment`), so the user always sees every instruction an agent will receive. `SyncBriefFormat` is the single place that writes what each sync agent gets (start folder, attached folders, files, instructions); `SyncRepository.planSync` returns it without writing anything, so the sync pages show exactly what is sent.
- `tracker/` and `harness_history/` are a contract shared with the skills in `.claude/skills/` and `tool/harness_history.dart` (the CLI the skills use to commit versions and mark projects synced): when you change their shape, update `tracker/README.md`, the models in `external/dto/models`, the CLI and both skills together.

### UI feature
Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`, `components/` (reference: `ui/principle_detail`, `ui/project_detail`; `ui/projects`, `ui/principles`, `ui/proposals`, `ui/syncs` and `ui/features` are tabs built by the shell route, so they have no route of their own).
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`ProjectsStore`, `PrincipleDetailStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, paired with its own component (`projects_<state>_component.dart`): `initial`, `loading`, `empty`, `success`, `failure`; no others. A deleted project or principle leaves its page `empty`, and the page closes. Data lives only in the state where it exists (`success(List<ProjectOverviewEntity> projects)`), so nothing is `late` or nullable waiting for a load: "projects is null" can't happen. Never split one screen into several states that build the same component with small changes (`ready` / `submitting`, `editing`, `loadingMore`): that difference is data inside the state (`NewProjectStoreState.success(tree, isSubmitting: true)`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`), the page before the controller has acted: a blank frame on a page that loads on open. Only the controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style fields with `notifyListeners`, without the package) for what exists whatever the state is: the selected tab, a filter, form controllers (`ProposalDetailStore.selection`, `VersionsStore.expandedPaths`, `NewProjectStore.parent`). A value that only exists once loaded goes in its state instead. A page or dialog with a single screen has fields only, no sealed state (`AddProjectStore`, `LayerFormStore`, `AddProposalStore`, `CommitStore`: `isSubmitting`, `failure`, and a done field the dialog pops on; `ShellStore`, `TerminalStore`): don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears. A page with nothing to hold has no store (`SplashPage`).
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, widgets): they only assign fields and create the objects the class owns in field initializers (a store's `TextEditingController`, `TerminalSession.terminal`). No loading, I/O, subscriptions, listeners, `init()` calls, computation or branching; that starts in an explicit method (`controller.init()`, called by the page after the first frame; `TerminalSession.start`) or a getter (`ClaudeDatasource.claudeDirectory`).
- **The store holds all state** that affects what the user sees or submits: data, form values, selections, tabs, filters, toggles, expanded items, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, form keys…) or subscription needed to restore the widget as the user left it. Judge by effect, not by type: "it's only a controller" is no reason to keep it in a widget. The store creates and disposes those controllers; **pages and components keep no variables of their own** (reference: `AddProposalStore` + `AddProposalDialog`, `CommitStore`).
- That is what makes a widget 100% recoverable: it can be disposed and rebuilt any number of times and come back exactly as it was (typed text, selection, scroll position), because the store outlives it. Keep the store as high as the state must survive (the route, or the shell for state shared across tabs).
- **A small widget may keep a controller that only animates what the store already says.** An expand button's `AnimationController` can live in the button, as long as `isExpanded` is in the store. Pages never use this exception.
- **Per-item state goes in nested stores.** A `ProjectsStore` (or its success state) can hold a list of per-item stores (`ProjectItemStore`), each with its own `isExpanded`, and its controller too when that matters. Don't stretch the small-widget exception to cover per-item state.
- Submitting is the controller's job: it calls `store.formKey.currentState?.validate()`, reads the store's controllers and selections, and resets them when a form opens (`ProposalsController.addProposal`, `startAdding`). Widgets only supply `validator` callbacks (they need `context.l10n`) and call back with no arguments.
- When unsure whether something belongs in the store, ask.
- **Controllers are `const`, stateless plain classes** (`ProjectsController`): only `final` injected dependencies (repositories positional, stores as `required` named, child controllers). No mutable fields, `late`, caches, flags, timers or subscriptions of their own: those live in the store (e.g. the `tracker/` watch subscription, started by `startWatchingChanges` and kept in `store.changesSubscription`). They set the store's state, form fields and subscriptions and nothing else UI-related.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();` (a field-only store: `store.failure = result.failure;`). Never swallow errors; the global handler reports them.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`): one component per state, one state per component.
- **Opening a page never builds everything at once.** The page shows its light `initial` / `loading` frame first and loads off the UI thread. Long content goes in lazy slivers (`CustomScrollView`, `SliverList.builder`), never a long `Column`: long markdown is rendered block by block (`MarkdownBlocksFormat`), diffs line by line (`SliverCodeDiffWidget`), and `MarkdownSplitDiffView` diffs in an isolate. Shell tabs are built and loaded the first time they're opened (`ShellStore.openedTabs`), and only opened tabs refresh on changes. Images built from bytes use `BytesImage`, so unchanged bytes aren't decoded again.
- Widgets for one feature go in its `components/`; design-system ones in `packages/app_design_system`.
- Naming: `XComponent` is a page section owned by that page (`PrincipleHeaderComponent`); `XWidget` is a small reusable piece. Role suffixes `_dialog`, `_tile`, `_modal`, `_builder` stay.

### Routing
Every screen must open from a URL alone, like a web app.
- Inputs are primitives in path/query params. Never feed a screen objects via `extra`, constructors or globals. Detail screens take an **id** and load in their controller.
- `getRouteFromParams` rebuilds the full route from params only. Params are nullable and parsed leniently (`int.tryParse(params['id'] ?? '')`).
- **Expect missing or invalid params.** `hasValidParams` is never called by the router, so every screen that takes params must cope: the controller sets a failure state with `InvalidRouteParamsFailure`, and the page gives it its own text.
- Each feature has `XRouteConfig extends AppRouteConfig` (static `basePath`, `hasValidParams`, `getRouteFromParams`) and `XRoute extends AppRoute` (`toPath`, `toScreen`), registered in `ui/app/app_routes.dart`. The route builds the stores and controllers (`ShellRoute`, `PrincipleDetailRoute`). Ids here are the principle, proposal or sync id and the project name (`/principle?id=0001-enum-suffix`, `/proposal?id=0002-…`, `/sync?id=0003-audit-2026-12-08`, `/alignment?id=0001-app_template-2026-12-09`, `/new-sync`, `/project?name=music_lib`, `/shell?tab=principles`).
- Navigate with typed routes (`context.goToRoute(XRoute(...))`, `context.pushRoute(...)`), never raw paths.

### Dependency injection
- Register datasources and repositories in `AppDependencies._registerAll` as `registerFactory<Interface>(() => Impl(i.get(), ...))`. Never controllers or stores; routes build those, and `main.dart` the app-wide ones.
- Debug/mock variants are chosen at registration by an `EnvironmentSettings` flag, never `if (mock)` inside production classes.
- **Scoped containers:** a route group can own a `GetIt.asNewInstance()` container (`ui/shell/shell_dependencies.dart`) for things shared only within it. New contexts with shared state get `<context>_dependencies.dart` next to their routes file.
- **Locator-resolved dependencies are positional, interface-typed params** in every layer: `ProjectRepositoryImpl(i.get(), i.get())`, `PrincipleDetailController(AppDependencies.get(), AppDependencies.get(), id: id, store: store)`. Everything the caller builds or chooses (stores, child controllers, `appController`, route params) is `required` named.
- **Only routes use a service locator.** Exceptions: the containers' own registration and bootstrap in `main.dart`. Deeper dependencies are passed through constructors from the route.

### Settings
- Saved settings (theme, language and the app's own) go through `feature_settings` (`../feature_lib/packages/`, see its `README.md`): typed values, defaults, saving and changes as streams. Don't write a settings store, repository or storage by hand.
- The app declares its own in one `SettingsPlugin` (`ProjectTrackerSettings`, in `domain/settings/`). To add one, declare it there and list it in `settings`; read it with `settings.get(...)`, change it with `settings.set(...)`, and react to it with `settings.watch(...)`.
- There is one `Settings`, a singleton in `AppDependencies`, loaded in `main.dart` before the first frame. `AppWidget` saves what waits before the app closes.
- Settings open in a dialog, not a route: the app's own `AppSettingsDialog` (`ui/settings`), shown by the shell and built from `feature_settings_components`: rows, groups and layouts that take values and callbacks and know nothing about `feature_settings`. Use its rows before writing one; when one is missing, suggest adding it there.

### Git
- Git on the projects goes through `feature_git` (`../feature_lib/packages/`, see its `README.md`): `GitOperationsRepository` for many projects at once, `GitDatasource` inside this app's own datasources, and its entities (`FileDiffEntity`, `WorkingTreeEntity`…) everywhere. Don't run `git` by hand for what it covers. Only the harness's own history and file states (`HarnessHistoryDatasource`, `HarnessDatasource`), the source file count (`SourceStatsDatasource`) and the template's `git init` stay here.
- It is pure Dart, so `tool/harness_history.dart` can use it. Never import `feature_git_components` (Flutter) outside `ui`.
- The projects page is the app's own, built from `feature_git_components`; `ui/git/app_git_texts.dart` gives them the app's strings. `GitRepositoriesView`, the package's ready page, isn't used here.

### Configuration
- Compile-time only, via `EnvironmentSettings` (`lib/src/domain/environment_settings.dart`, `String/bool.fromEnvironment`) fed by `--dart-define-from-file=.env`. New keys go in `.env` and `example.env`.
- Keys: `TRACKER_DIRECTORY` (absolute path of `tracker/`; defaults to `tracker`, relative to the working directory), `PROJECTS_DIRECTORY` (where new projects are created; defaults to the folder holding this repo), `ANDROID_STUDIO_COMMAND` (default `android-studio`), `HARNESS_HISTORY_DIRECTORY` (defaults to `harness_history` next to `tracker/`), `CLAUDE_DIRECTORY` (defaults to `~/.claude`), `IS_PRODUCTION`.

### Tests
- Mirror `lib/` under `test/src/`. Name tests `given ... when ... then ...`.
- Widget tests inject fake repositories and stores (`mocktail`); no real backend.
- Visual checks may render scratch goldens outside the repo; don't commit new goldens unasked.

## Code style

- `dart analyze` also runs `architecture_lints` (`../feature_support_lib`, its README lists every rule); new code follows them. Known leftovers: the copied files in `packages/app_terminal/lib/src/view/xterm/`, and class names the lints have no suffix for (`TerminalSession`, `TerminalProcess`, `DockTab`, `AgentChatChannel`…).
- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **No comments**, except `// BUG:`, `// TODO:` and `// REFACTOR:`, and `///` before a declaration for something truly non-obvious (a quirk, a measured threshold, a workaround).
- Enum types end with `Enum` and live in a file named after them: `FixModeEnum` in `fix_mode_enum.dart` (values stay plain: `FixModeEnum.harness`). Generated code is exempt.
- Small single-purpose classes; split rather than grow. Prefer `const` constructors and immutable state.

## Coupling and duplication

A guide, not a rule: don't duplicate or extract by reflex. Validated code (a page, a datasource, a feature folder) should be liftable and copyable with little untangling.
- **Duplicate rather than tie together.** When two segments need the same few lines, copying is often better than a shared helper both now depend on.
- **Extract only with a real purpose:** a meaningful named operation, hidden complexity, or a true single point of change.
- **No webs of calls:** no features reaching into each other's controllers, stores or components. Dependencies flow one way, through constructors. Navigating to another feature's route is fine. Example of copying on purpose: `ProposalStatusWidget` and `ProposalDetailStatusWidget` are twins, each owned by its feature; the shared part is `StatusChipWidget` in `app_design_system`.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`, routing, design system, API formats) in a domain contract or a package, never via a helper borrowed from another feature.

## Domain-specific rules

- The app edits a tracked project's files only when the user asks, from its UI: **Apply** on a harness preview Claude wrote or on a sync's suggested `CLAUDE.md`, and **Fetch** / **Commit** / **Push** (after a review of what is sent, never by force). Otherwise only Claude edits them, through the skills, and Claude never commits there unless the user starts a commit agent.
- Principles, proposals and sync reports are written by Claude and read leniently: unknown `status` values read as `failed`, missing fields as empty, so a half-written file never crashes the app.

## Don't touch without asking

- `.env` and any secrets or signing files (`key.properties`, `*.jks`).
- Version in `pubspec.yaml`.
- `tracker/` content outside the skills' procedures (don't clean up, renumber or delete principles, proposals or syncs unless asked).
- Other projects' code: only their harness files change, via the skills.

## Git

- The history still carries the template's commits; start fresh (`rm -rf .git && git init`) only if the user asks.
- **Commit only when the current request asks for it.**
