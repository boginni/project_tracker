# Code map

Where things live and how the main pieces fit, moved out of `CLAUDE.md` so the rules stay short. Read the part you need; the code is the final word, so fix this file when it drifts.

## Vocabulary, in detail

Principles, alignment checks, proposals, syncs and workspaces are described in `../sandbox/docs/code-map.md`, where their pages live now; their `tracker/` formats are in `tracker/README.md`.

- *lineage* (`ProjectLineageEntity`): a project's setup and group, and how many *versions behind* it is. A *version* (`HarnessVersionEntity`) is a commit in `harness_history/`, the git repo mirroring every layer's and project's harness files.
- *activity* (`ProjectActivityEntity`, `tracker/projects/<name>/`): goals, reminders, tasks (`ProjectTaskEntity`, todo → running → to test → done), working tree and recent sessions; hidden in the UI for now.
- *base comparison* (`BaseComparisonEntity`): how a project's harness files differ from its setup template. *preview* (`HarnessPreviewEntity`, `tracker/previews/<name>/`): a harness update an agent wrote for the user to apply or discard.
- *run settings* (`RunSettingsEntity`, `tracker/settings.json`): the default `flutter run` device; a project may override it.
- *agent run*: a session the app started with a task. `TerminalRepositoryImpl.startAgent` gives it a session id and saves it in `tracker/agent_sessions.json`; `AgentRunFormat` recognises it; the project page lists it apart from the user's conversations.
- *library* / *feature*: `FeatureMapFormat` decides which projects are libraries (packages and no app, ships `feature_*` packages, or depended on by path) and links each `LibraryFeatureEntity` to the projects using it (`FeatureMapEntity`, from `pubspec.yaml` path dependencies).

## Datasources

All in `external/datasources/`.
- `TrackerDatasource`: the `tracker/` JSON ledger. `TrackerSettingsDatasource`: `tracker/settings.json` for `feature_settings`.
- `HarnessDatasource`: a project's harness files and their git state. `HarnessHistoryDatasource`: the `harness_history/` git repo (mirror, diff, commit, log). `HarnessPreviewDatasource`: `tracker/previews/<name>/`.
- `TemplateDatasource`: copies a setup's template into a new project, renaming its package name in contents and paths, then `git init`.
- `DesktopDatasource`: Android Studio, `xdg-open`, a terminal emulator.
- `ProjectActivityDatasource`: `tracker/projects/<name>/`.
- `FlutterDatasource`: `flutter devices`, whether a project is a Flutter app.
- `ProjectIconDatasource`: a project's icon candidates: a root `icon.png` first (how libraries get one), then Linux, Android (the icon its manifest names), macOS, iOS, web, Windows. The repository skips an icon byte-identical to the same file in another tracked project or a setup template; that is how Flutter's stock icons are recognised.
- `TerminalDatasource`: starts a shell through `app_terminal`'s `PtyDatasource`.
- `PubspecDatasource`: a project's root and `packages/*` `pubspec.yaml` (name, version, description, path dependencies).
- `IncomingCommitsDatasource`: the upstream's commits a project doesn't have yet (until `feature_git` has them).
- `FolderPickerDatasource`: the folder dialog, through `feature_file_picker`'s `FilePicker`. `RunOptionFilesDatasource`: entry points and env files for the run options.
- `WakaTimeDatasource`: `~/.wakatime/wakatime-cli`: today's summary, and `--sync-ai-activity`, which `WakaTimeSyncController` (app-wide, off `AppController`) runs every 2 minutes.

**In an isolate.** Every page load and poll that reads files or runs `git` runs off the UI thread. These datasources own their isolate run through `IsolateDatasource` (`Isolate.run`; tests pass an inline one) and hold only plain datasources, never the `AgentAdapter`'s sessions or usage: `ProjectOverviewDatasource`, `ActivityDetailDatasource`, `FeatureMapDatasource`, `HarnessTreeDatasource` (the single place that nests setups, groups and projects and decides how far behind a project is), `HarnessSnapshotDatasource`, `HarnessComparisonDatasource`, `TrackerFingerprintDatasource`.

**Formats** (`external/formats/`): pure reading and writing of text. `RunOptionCommandFormat` is the single place that turns a run option into a command; `FeatureMapFormat` (used by the MCP server) the single place that finds libraries.

## The coding agent

From `feature_agent` / `feature_agent_claude` (`../feature_lib`). One `AgentAdapter`, a lazy singleton in `AppDependencies` built by `ClaudeAgentAdapterFactory` (it remembers how far it has read `~/.claude`):
- `provider` (`AgentProviderEntity`), `chat` (`AgentChatRepository`), `command` (the terminal command `TerminalRepository.startAgent` runs), `runs` (`AgentRunsRepository`: an unattended agent's status from the session id it saved; also part of the `tracker/` watch fingerprint, so pages refresh when an agent stops);
- optional `sessions` (live sessions and a folder's conversations) and `usage`. Code that needs an optional one takes the `AgentAdapter` and copes with null.

Each chat's record (provider, model, session id, the user's name for it, folder) and history are saved in `tracker/chats/` (git-ignored) through `AgentChatHistoryRepository`. A resumed chat replays the app's own history a page at a time, falling back once to the agent's (`AgentChatRepository.history`), which it then keeps. A chat can attach folders (`StartAgentChatParamsEntity.addDirectories`, Claude's `--add-dir`); a group's chat attaches its members.

## The agents drawer

The side dock, class names `TerminalDock*`, in `packages/app_terminal`: `TerminalDockOverlayView`, `TerminalDockStore<T>`, `TerminalDockController<T>`, generic over the app's tab type `DockTab`. `TerminalSession` owns the xterm `Terminal`, its selection and scroll controllers and the output pipeline; `TerminalPaneView` shows one session (one pane at a time); `closeSession` closes them. The package carries a patched copy of xterm's view and painter in `lib/src/view/xterm/` (see its README).

App glue in `ui/terminal`: `TerminalController extends TerminalDockController<AgentChatStore>` adds `openAgentTerminal`, `openSession`, `openChat` / `closeChat`; `TerminalDockPage` gives the dock its labels (`terminalDockLabels`), its buttons and `AgentChatComponent` as the tab view. The `TerminalDockStore<AgentChatStore>` is built in `main.dart`; the `TerminalController` hangs off `AppController`, and routes pass it on (`AppDependencies.get<AppController>().terminalController`).

Sections (`DockSectionEnum`): agents and runs (a session opened with `isFlutterRun` goes to runs). Runs have tabs. Agents show a card per chat and session (`AgentChatCardWidget`: project, status, latest line) until one is opened. Each chat is an `AgentChatStore` (implements `DockTab`, knows its `workingDirectory` and its `project`, a `ProjectIdentityEntity`, shown above the message box). Enter sends and goes back to the cards, Ctrl+Enter sends and stays. The broadcast (`ui/broadcast`, `BroadcastController` off `AppController`) sends one message to several projects, in place of the cards.

## The agents page

The first page of the rail (`ShellRailDestinationEnum`: agents, projects, others; WakaTime sits behind others, in `ShellOthersBar`). From top to bottom:
- usage numbers (fixed-size `UsageCard`s, three rows);
- *other agents*: two tiles opening a dialog, the agents outside the app and the chats a broadcast started (`AgentChatStore.isFromBroadcast`);
- *open projects* (`ProjectTrackerSettings.openProjects`) and *open groups* (`openGroups`), fixed-size cards, one `OpenProjectStore` each, whose git counts (`GitCountsEntity`, summed over the members for a group) load on their own. A group is a `ProjectIdentityEntity` with `memberPaths` (`ProjectRepository.getGroupIdentities`); its chats start in its folder with the members attached, and it has no Run menu.

Card menus: **More** (where to open it, `OpenInTargetEnum`), **Run** (its *run options*, with run, run again and stop: `AgentsController.runOption` / `rerunOption` / `stopOption`; a run is found by its session title in the drawer's runs), **Chat** (new chat, running agents, recent chats).

Run options: `RunOptionEntity` of a `RunOptionKindEnum` kind (flutter, dart, python, shell, or group, which runs its `members` together), saved per project in `projects.json` as `runOptions` (format in `tracker/README.md`); edited in `RunOptionsDialog` over `RunOptionsEditorStore` / `RunOptionsEditorController`. The dialog and the Run menu show groups first, then the individual runs; in the dialog each can be dragged within its section (`reorder`, which keeps groups first in `projects.json`) and copied (`duplicate`).

## Other pages

- `ui/projects`: the projects page, from `feature_git_components`; its selection bar (`ProjectsSelectionBarWidget`) has git behind one menu plus broadcast, open in agents and run; `ui/git/app_git_texts.dart` gives them the app's strings. Group headers are list tiles: tapping one shows the group's page in the side panel (`ProjectsController.selectGroup`), and their arrow collapses the section (`ProjectsStore.collapsedSections`). Locked projects (`lockedProjects`) can't be selected.
- `ui/group_detail` (`/group?id=music`): the group's summed git counts and its members, and Open in agents.
- WakaTime (`ui/wakatime`): today's hours.
- `ui/mcp`: `feature_mcp_components`' `McpConnectionPage` with the app's strings (`app_mcp_texts.dart`). The server itself: `bin/project_tracker_mcp.dart`, composed in `lib/src/mcp/` (`McpDependencies`, `ProjectTrackerMcpSettingsFactory`, `agent_guide_text.dart`, `ProjectJsonFormat`, one `XToolController extends McpToolController` per tool in `tools/`).
- Images from bytes use `BytesImage`, so unchanged bytes aren't decoded again.

## Shared packages in use

From `../feature_support_lib` and `../feature_lib`, by path: `error_handler_with_result` (`Result<T>`, `Failure`), `custom_go_router`, `feature_settings` / `feature_settings_components`, `feature_git` / `feature_git_components`, `feature_auth` / `feature_auth_settings` / `feature_auth_sandbox` (the account, signed into the sandbox for now; sign-in routes in `ui/auth/` copied from `../feature_lib/lib/src/ui/auth/`), `feature_mcp` / `feature_mcp_components`, `feature_file_picker`, `feature_custom_file_picker` (the `FilePicker` in DI, with `FlutterProjectIconPlugin`), `feature_program_logos` (`ProgramLogoWidget`), `feature_agent` / `feature_agent_claude`, `architecture_lints`.
