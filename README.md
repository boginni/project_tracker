# Project Tracker

Keeps one Claude Code harness consistent across many projects.

The main harness (each setup template's `CLAUDE.md` and `.claude/`, plus group layers) is the guide. You write **proposals** that change it, run **syncs** that check whether each project's code respects it, and keep the **principles** it is built on. This Flutter desktop app shows it all live; Claude, in a terminal or chat opened here, does the harness work.

## How to use it

Harness changes go through **proposals** (write one in the app, refine it with Claude, apply it to its layer; `.claude/skills/harness-proposal`). Projects catch up through a **sync** (the app's Sync tab, `.claude/skills/harness-sync`) or a proposal's per-project fixes. **Principles** are recorded only (`.claude/skills/harness-principle`, or the Principles tab); nothing reads them yet. Things you can say in a terminal here: "track ~/StudioProjects/gamerpg", "sync violin_app" (merge its layers), "audit the music projects", "refactor what the last sync found", "drop the enum principle". Nothing is committed in the other projects; review their diffs yourself.

Ledger format: [`tracker/README.md`](tracker/README.md).

## Harness layers

Up to three levels: **setup → group → project**.

- A **setup** is a template project (`app_template`, `super_app_template`). Its `CLAUDE.md` and `.claude/` are the main harness, and **New project** copies it (renamed, without build output or `.env`, with a fresh git repo).
- A **group** (e.g. `music`: violin_app, vaibe_piano, music_transcriber, music_lib) follows a setup and adds its own `CLAUDE.md` layer. **Ask Claude with the whole group** opens Claude in the group's folder with every member attached, for cross-project work such as extracting a feature into `music_lib`.
- A **project** follows a group or a setup (set it on the project's page). It shows **N versions behind** when a version changed a layer above after its last sync. Say "sync violin_app" (or "sync the music group") and Claude merges the layers into its CLAUDE.md, keeping what is specific to the project.

Proposals can be scoped: "for the music projects, …" goes to the music layer only.

## The app

```bash
cp example.env .env   # set TRACKER_DIRECTORY to this repo's tracker/ folder
flutter pub get       # needs ../feature_support_lib and ../feature_lib next to this repo
flutter run -d linux --dart-define-from-file=.env
```

- **Projects**: a split view. On the left, the projects grouped by their group (or setup), each with its branch, changed files, commits to push or pull, live agents and refactors needed; on the right, the selected project's page, which keeps its state when you switch. Tick projects (or a whole group) for bulk actions: **Fetch**, **Commit** (review each diff and write its message, one message for all, or one Claude agent per project writing the messages), **Push** (see each project's commits first, and untick the ones to leave; never forced, and a new branch is published) and **Run**. **Run on …** in the header sets the default device (`flutter run -d`); a project's **Run** menu overrides it. **New project** creates one from a setup or group; **Add existing project** tracks a folder (type its path or pick it with the folder button).
- **A project's page**: **Overview** lists its Claude sessions (live ones started in the app have **Show**, ended ones **Resume**) and its uncommitted work with each file's diff. **Harness** shows the lineage, how its harness differs from its base (the setup template) file by file, and **Preview update**: Claude writes the merged harness to `tracker/previews/<name>/` without touching the project, and you **Apply** or **Discard** it after reading the diff. Below: its harness files. Run, Claude, terminal and Android Studio are in its toolbar. (Tasks, goals and reminders are hidden for now.)
- **Harness**: the setup → group → project tree. Open each layer's CLAUDE.md, ask Claude in a setup or with a whole group, create setups and groups.
- **Features**: the shared libraries (`../feature_support_lib`, `music_lib`) and which projects use each of their packages, as a graph: libraries, their features, and lines to the projects depending on them by path in their `pubspec.yaml`. Click a library, feature or project to highlight its chain. A tracked project with packages and no app of its own counts as a library.
- **Principles**: the ideas the main CLAUDE.md is built on: what you said, why it exists, where CLAUDE.md reflects it, and its exceptions, written as `tracker/principles/WRITING.md` says. **New principle**, **Edit**, **Mark as active** / **Move to under analysis** and **Delete** manage them. **Improve writing** shows exactly what an agent will be sent, then starts it; it writes a suggestion you see as a diff and **Apply** or **Discard**. **Check alignment** tests the main CLAUDE.md against every active principle like a unit test (aligned, weak, missing, confusing or misguided, with quoted evidence and suggested wording); it shows the agent's instructions first, and the latest verdict appears on each principle.
- **Proposals**: change proposals, the documents explaining a harness change (before, after, why). **Write a proposal** starts a draft you write in the app's editor; **Refine with Claude** opens a chat that validates it, finds examples in the projects and expands it to `tracker/proposals/TEMPLATE.md` in the style of the earlier ones; **Mark as ready** opens it. **Import a file** brings in a `.md`, or paste one to Claude and ask it to store it. A proposal's page shows the document, applies it to its layer through Claude, and lets you tick projects, choose **Harness + docs** (update the harness and note the code that would benefit in the project's `docs/harness/pending-fixes.md`) or **Full refactor** for each, and start one Claude agent per project. Each fix's outcome shows next to the project.
- **Sync**: checks whether each project's code respects its CLAUDE.md (like a proposal's fixes, but against the whole guide instead of one planned change). **New sync** lists the projects by group with their lines of code and a rough time estimate; tick projects (or a group, and **One agent for the group** to run it as one slower session that sees the group as a whole), pick **Report only** or **Check and fix** (one pass, cheaper than a report followed by a refactor), and start one agent per target. Agents run unattended in auto mode and follow `tracker/syncs/PROCEDURE.md`: they survey the code, count a departure only when they can quote the guide line it breaks, judge it fine, minor or major (departing is fine when it beats a workaround), and give a verdict; "in line, nothing to fix" is the expected result. In serious doubt they leave the code and report it. A sync's page shows the summary for everyone and each project's card; the results stay, so **Refactor N projects** can start the refactors later, one agent per project.
- **Agents**: every live Claude session on this computer (the app's and your own terminals'), with its status (busy, waiting, idle) and tokens, as a list or as a grid of live terminals. On top: tokens in the current 5-hour window (estimated), the last hour, today and the last 7 days, read from Claude Code's local transcripts; hover a number for the input / cache / output split.
- **Versions**: git for harnesses. Every edit to a harness file (setup, group or project) shows as a pending diff until you commit it as a version; each version shows its diff, the projects it affects and which are behind. **Apply to N projects behind** opens Claude to sync them; **Ask Claude to refactor** opens Claude in a project to list and fix the code the change breaks. History lives in `harness_history/` (`dart run tool/harness_history.dart` for the command line).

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

## Structure

```
lib/src/
  domain/     entities, repository contracts, failures, EnvironmentSettings
  external/   TrackerDatasource (tracker/ JSON), HarnessDatasource (harness files + git), repositories
  ui/         shell (rail), projects, project_detail, principles, principle_detail, proposals, proposal_detail, syncs, new_sync, sync_detail, versions, agents, splash
packages/     app_assets, app_design_system, app_l10n, app_terminal, markdown_diff (more from ../feature_support_lib and ../feature_lib)
tracker/      the ledger Claude writes
.claude/      harness-proposal, harness-sync and harness-principle skills
```

```bash
flutter analyze
flutter test
flutter test integration_test -d linux
cd packages/app_l10n && flutter gen-l10n
```
