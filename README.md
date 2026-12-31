# Project Tracker

Keeps one Claude Code harness consistent across many projects.

The main harness (each setup template's `CLAUDE.md` and `.claude/`, plus group layers) is the guide. You write **proposals** that change it, run **syncs** that check whether each project's code respects it, and keep the **principles** it is built on. This Flutter desktop app shows it all live; Claude, in a terminal or chat opened here, does the harness work.

## How to use it

Harness changes go through **proposals** (written and refined in `../sandbox` or through `.claude/skills/harness-proposal`, then applied to their layer). Projects catch up through a **sync** (`.claude/skills/harness-sync`, or the sandbox's Sync tab) or a proposal's per-project fixes. **Principles** are recorded only (`.claude/skills/harness-principle`, or the Principles tab); nothing reads them yet. Things you can say in a terminal here: "track ~/StudioProjects/gamerpg", "sync violin_app" (merge its layers), "audit the music projects", "refactor what the last sync found", "drop the enum principle". Nothing is committed in the other projects; review their diffs yourself.

Ledger format: [`tracker/README.md`](tracker/README.md).

## Harness layers

Up to three levels: **setup → group → project**.

- A **setup** is a template project (`app_template`, `super_app_template`). Its `CLAUDE.md` and `.claude/` are the main harness, and **New project** copies it (renamed, without build output or `.env`, with a fresh git repo).
- A **group** (e.g. `music`: violin_app, vaibe_piano, music_transcriber, music_lib) follows a setup and adds its own `CLAUDE.md` layer. **Ask Claude with the whole group** opens Claude in the group's folder with every member attached, for cross-project work such as extracting a feature into `music_lib`.
- A **project** follows a group or a setup (set it on the project's page). It shows **N versions behind** when a version changed a layer above after its last sync. Say "sync violin_app" (or "sync the music group") and Claude merges the layers into its CLAUDE.md, keeping what is specific to the project.

Proposals can be scoped: "for the music projects, …" goes to the music layer only.

## The app

```bash
cp example.env .env
flutter pub get       # needs ../support_lib and ../feature_lib next to this repo
flutter run -d linux --dart-define-from-file=.env   # or -d macos
```

It runs on Linux and macOS. `./install.sh` installs it: in the Linux applications menu, or in `~/Applications` on a Mac. It finds `tracker/` on its own: in the repository it runs from, else `~/StudioProjects/project_tracker/tracker`; new and cloned projects go beside that repository. **Settings > Folders** chooses others, saved only on that computer and used from the next start.

- **Projects**: a split view. On the left, the projects grouped by their group (or setup), each with its branch, changed files, commits to push or pull, live agents and refactors needed; on the right, the selected project's page, which keeps its state when you switch. A tracked project whose folder isn't on this computer (the ledger came with a clone of this repo) shows **Not cloned**. Tick projects (or a whole group) for bulk actions: **Fetch**, **Clone the missing ones** (clones each into its tracked path from the remote saved in the account; one with no saved remote is reported; a banner above the list shows which one is being cloned, or why it can't start), **Commit** (review each diff and write its message, one message for all, or one Claude agent per project writing the messages), **Push** (see each project's commits first, and untick the ones to leave; never forced, and a new branch is published) and **Run**. **Run on …** in the header sets the default device (`flutter run -d`); a project's **Run** menu overrides it. **New project** creates one from a setup or group; **Add existing project** tracks a folder (type its path or pick it with the folder button).
- **A project's page**: **Overview** lists its Claude sessions (live ones started in the app have **Show**, ended ones **Resume**) and its uncommitted work with each file's diff. **Harness** shows the lineage, how its harness differs from its base (the setup template) file by file, and **Preview update**: Claude writes the merged harness to `tracker/previews/<name>/` without touching the project, and you **Apply** or **Discard** it after reading the diff. Below: its harness files. Run, Claude, terminal and Android Studio are in its toolbar. (Tasks, goals and reminders are hidden for now.)
- **In `../sandbox`**: the harness tree, features map, principles and alignment checks, proposals, syncs, versions, workspaces and color schemes moved to the sandbox app, which reads this repo's `tracker/` (run it with `TRACKER_DIRECTORY` pointing here). The skills here still write all of it, so "sync violin_app" in a terminal works as before.
- **Agents** (the first page): usage numbers on top (tokens in the current 5-hour window, the last hour, today and the last 7 days), then the agents outside the app and the chats a broadcast started, then the **open projects and groups**: a card each, kept whether or not an agent runs in it, with its git counts, a **Git** button beside them (fetch, review and commit, commit all changes, the agent commits, push, Git remotes; a group's acts on every member; the project's page has the same button) and **More** (open in Files, Android Studio or a terminal, **Git remotes**: list, add, edit and remove the project's remotes, also opened by its *No remote* warning, and **Install**: the project's own install script if it has one, such as an app with a tray icon, else `tool/install_linux_app.sh`, which builds the Flutter Linux app and adds it to the applications menu, or on a Mac `tool/install_macos_app.sh`, which builds the macOS app and copies it to `~/Applications`), **Run** (its run options, with run, run again and stop) and **Chat** (new chat, running agents, recent chats). **Open** on a project's or group's page adds its card. A commit with an empty message is committed as `bulk commit`.
- **Setup steps** (a card's **Run** menu): **Set up project** runs the commands a project needs after it is cloned, in order, stopping at the first that fails. Dart and Flutter projects have default ones (`pub get`, `gen-l10n`, `build_runner`, in the project and its `packages/`); **Setup steps** edits them.
- **WakaTime**: today's hours. Without an API key the page says how to add one, and the agents' time isn't sent until then.
- **Secrets**: each project keeps its secret files (`.env`, `firebase_options.dart`, `google-services.json`…) in an ignored `secrets/` folder that mirrors where they belong (`secrets/lib/firebase_options.dart`). **Secrets** (the card's More, or the key button in the projects page's selection bar) opens a dialog with each file, its path and whether the project's copy changed or isn't installed. **Push** encrypts each file with AES-256-GCM and saves it in the account under `users/{uid}/projects/{name}/secrets`; **Pull** decrypts them into `secrets/` and back where each belongs; **Install** copies `secrets/` where each file belongs; **Save** copies the changed files back into `secrets/`; **Check** looks for files commonly holding secrets (`.env*`, `firebase_options.dart`, `google-services.json`, `key.properties`, `*.jks`, `*.pem`…) that `secrets/` doesn't have yet, to add them. Opened for many projects, it lists the projects instead, and those whose files changed are left out until saved on their own. The key is a file chosen or created in Settings → Secrets; copy it to your other computers yourself, since without it nothing can be read. A group's chats start in the group's folder with every member attached.
- **Remotes**: projects and cards warn when a project has **no remote** (it can't be cloned elsewhere), a **branch not published**, or is **out of sync** (the remote has commits this machine doesn't, as of the last fetch); cards show the branch just above the agents.
- **Account projects** (the cloud icon in the projects header): signed in, your account keeps each project's name, remote, setup and group in Firestore. **Save this machine's projects** uploads them, with every group (its `group.json` and `CLAUDE.md`) and setup (its template by project name); on another machine, tick the ones not there and **Clone** them all into the projects folder, tracked right away, after recreating the groups and setups they need. **Add** only tracks them, so they show as **Not cloned** until you clone them, there or with **Clone the missing ones**. Projects without a remote are listed but can't be cloned. Needs a Firebase project: set `FIREBASE_API_KEY` and `FIREBASE_PROJECT_ID` in `.env` (without them, sign-in stays on the offline sandbox), enable Email/Password sign-in, create the Firestore database and deploy `firestore.rules`.
- **Groups**: on the projects page, a group's header is a row like a project's (its arrow folds the group's projects away); clicking it shows the group in the side panel: the members' uncommitted files, commits to push and commits to pull, summed, and each member with its own counts.

It polls `tracker/` and the harness files every 2 seconds, so you can watch Claude work.

- **Chats**: the chat icon in the panel's header, or **Chat with Claude** on a project's page, opens a conversation with Claude Code rendered as widgets instead of a terminal: replies stream in as markdown, tool calls are one-line commands in the primary colour (click one to open it as a card with its output), permission questions get **Allow** / **Always allow** / **Deny**, **Stop** interrupts the turn, and the context size shows under the messages. New chats and Claude terminals start in the permission mode you last chose (switching auto mode or answering **Always allow** saves it); the gear icon in the side rail opens **Settings**, where you can change it. It runs `claude -p` in stream-json mode with the same CLAUDE.md, skills and login as the terminal. The domain is agent-neutral (`AgentChatRepository`), so another agent is a new datasource and repository.
- **Terminals**: a panel on the right, beside the page (Ctrl+` or the terminal icon at the bottom of the rail), with tabs. **Ask Claude** opens `claude -r --model claude-opus-5-5` (pick a conversation to resume, or start a new one) in this repo, for harness work. On a project's page, **Ask Claude here** and **Open terminal here** open one in that project's folder (for the refactors Claude pointed out). Sessions keep running while you navigate or hide the panel; drag its left edge to resize. Select with the mouse (double-click for a word): output pauses while text is selected, so Claude's redraws don't move it, and resumes when you copy, type or press **Resume**. Copy/paste/select all with Ctrl+Shift+C / V / A or right-click. The wheel scrolls Claude's full-screen view too. The terminal itself is the `app_terminal` package (`packages/app_terminal/README.md`). Agents the app starts with a task (syncs, refactors, proposal fixes, commit agents, preview updates) run with `--permission-mode auto`, so they never stop to ask for permission.

## MCP server

`bin/project_tracker_mcp.dart` is a Model Context Protocol server (over `feature_mcp`, from `../feature_lib`) that tells agents in any project how the user's projects share their harness and packages. It reads `tracker/` and the projects' `pubspec.yaml` files, and writes nothing.

| Tool | Answers |
| --- | --- |
| `get_guide` | Harness layers, libraries, and the rules for using or changing a shared package |
| `list_projects` | Every project under its setup and group, with its folder and `CLAUDE.md` |
| `get_project` | One project: its layers, the packages it uses and the ones it ships |
| `list_features` | Every library's packages, with the projects using each |

Build it once (again after changing it), then register it for every project:

```bash
dart build cli -t bin/project_tracker_mcp.dart -o build/mcp
claude mcp add --scope user project-tracker -- "$PWD/build/mcp/bundle/bin/project_tracker_mcp" --tracker "$PWD/tracker"
```

Use the built program: `dart run` prints build messages on standard output, which MCP keeps for its messages.

In the app, **Settings → Agents (MCP)** opens its page (from `feature_mcp_components`):
- **Status:** whether the program is built and registered, with **Build**, **Register** and **Unregister** buttons that run the commands shown.
- **What agents read:** the instructions and the guide, editable. Saved edits go to `tracker/mcp/instructions.md` and `guide.md`; agents read them the next time they connect, without a rebuild. **Reset to default** goes back to `lib/src/mcp/agent_guide_text.dart`.
- **Tools:** each tool with its description and arguments, and a switch that hides it from agents (`tracker/mcp/hidden_tools.json`).
- **Activity:** each agent session and every tool call, with what it sent and got back (`tracker/mcp/activity.jsonl`, not committed).

## Structure

```
lib/src/
  domain/     entities, repository contracts, failures, EnvironmentSettings
  external/   TrackerDatasource (tracker/ JSON), HarnessDatasource (harness files + git), repositories
  ui/         shell (rail), agents, projects, project_detail, group_detail, agent_chat, terminal, broadcast, wakatime, settings, mcp, auth, splash
packages/     app_assets, app_design_system, app_l10n, app_terminal, markdown_diff (more from ../support_lib and ../feature_lib)
tracker/      the ledger Claude writes
.claude/      harness-proposal, harness-sync and harness-principle skills
```

```bash
flutter analyze
flutter test
flutter test integration_test -d linux
cd packages/app_l10n && flutter gen-l10n
```
