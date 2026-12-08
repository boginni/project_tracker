# Project Tracker

Keeps one Claude Code harness consistent across many projects.

You tell Claude a rule in plain words, in a terminal opened here; Claude visits every tracked project, decides from that project's own context how its harness (CLAUDE.md, `.claude/`, lints) should change, applies it, and points out code that would need a refactor. This Flutter desktop app shows the result live.

## How to use it

```bash
cd ~/StudioProjects/project_tracker
claude
> when using enums, I want the file name to always end with _enum
```

Claude (via `.claude/skills/harness-rule`):

1. writes the rule to `tracker/rules/0001-enum-file-suffix/rule.json`;
2. for each project in `tracker/projects.json`, reads its harness, changes it where it fits (or reports it's already covered / not applicable), counts existing violations without touching code, and writes `tracker/rules/<id>/reports/<project>.json`;
3. ends with a table and the refactors worth doing.

Other things you can say: "track ~/StudioProjects/gamerpg" (then it applies all existing rules to it), "sync pending rules", "check the harnesses for drift", "actually, also for sealed classes", "drop the enum rule", "refactor the enums in music_lib". Nothing is committed in the other projects; review their diffs yourself.

Ledger format: [`tracker/README.md`](tracker/README.md).

## Harness layers

Up to three levels: **setup → group → project**.

- A **setup** is a template project (`app_template`, `super_app_template`). Its `CLAUDE.md` and `.claude/` are the main harness, and **New project** copies it (renamed, without build output or `.env`, with a fresh git repo).
- A **group** (e.g. `music`: violin_app, vaibe_piano, music_transcriber, music_lib) follows a setup and adds its own `CLAUDE.md` layer. **Ask Claude with the whole group** opens Claude in the group's folder with every member attached, for cross-project work such as extracting a feature into `music_lib`.
- A **project** follows a group or a setup (set it on the project's page). It shows **N versions behind** when a version changed a layer above after its last sync. Say "sync violin_app" (or "sync the music group") and Claude merges the layers into its CLAUDE.md, keeping what is specific to the project.

Rules can be scoped: "for the music projects, …" goes to the music layer and its projects only.

## The app

```bash
cp example.env .env   # set TRACKER_DIRECTORY to this repo's tracker/ folder
flutter pub get
flutter run -d linux --dart-define-from-file=.env
```

- **Projects**: a split view. On the left, the projects grouped by their group (or setup), each with its branch, changed files, commits to push or pull, live agents and refactors needed; on the right, the selected project's page, which keeps its state when you switch. Tick projects (or a whole group) for bulk actions: **Fetch**, **Commit** (review each diff and write its message, one message for all, or one Claude agent per project writing the messages) and **Run**. **Run on …** in the header sets the default device (`flutter run -d`); a project's **Run** menu overrides it. **New project** creates one from a setup or group; **Add existing project** tracks a folder.
- **A project's page**: **Overview** lists its Claude sessions (live ones started in the app have **Show**, ended ones **Resume**) and its uncommitted work with each file's diff. **Harness** shows the lineage, how its harness differs from its base (the setup template) file by file, and **Preview update**: Claude writes the merged harness to `tracker/previews/<name>/` without touching the project, and you **Apply** or **Discard** it after reading the diff. Below: rules and harness files. Run, Claude, terminal and Android Studio are in its toolbar. (Tasks, goals and reminders are hidden for now.)
- **Harness**: the setup → group → project tree. Open each layer's CLAUDE.md, ask Claude in a setup or with a whole group, create setups and groups.
- **Rules**: every rule with what you said, how Claude read it, and each project's report. When projects (or a setup template) need a refactor, a rule's page lets you tick them (or **Select all**) and **Start N agents**: one Claude agent per project, in its folder, refactors the code, verifies it and updates that project's report.
- **Proposals**: change proposals, the documents explaining a harness change (before, after, why). **Add proposal** imports a `.md`, or paste one to Claude and ask it to store it. A proposal's page shows the document, applies it to its layer through Claude, and lets you tick projects, choose **Harness + docs** (update the harness and note the code that would benefit in the project's `docs/harness/pending-fixes.md`) or **Full refactor** for each, and start one Claude agent per project. Each fix's outcome shows next to the project.
- **Agents**: every live Claude session on this computer (the app's and your own terminals'), with its status (busy, waiting, idle) and tokens, as a list or as a grid of live terminals. On top: tokens in the current 5-hour window (estimated), the last hour, today and the last 7 days, read from Claude Code's local transcripts; hover a number for the input / cache / output split.
- **Versions**: git for harnesses. Every edit to a harness file (setup, group or project) shows as a pending diff until you commit it as a version; each version shows its diff, the projects it affects and which are behind. **Apply to N projects behind** opens Claude to sync them; **Ask Claude to refactor** opens Claude in a project to list and fix the code the change breaks. History lives in `harness_history/` (`dart run tool/harness_history.dart` for the command line).

It polls `tracker/` and the harness files every 2 seconds, so you can watch Claude work.

- **Chats**: the chat icon in the panel's header, or **Chat with Claude** on a project's page, opens a conversation with Claude Code rendered as widgets instead of a terminal: replies stream in as markdown, tool calls are cards (click a finished one for its output), permission questions get **Allow** / **Always allow** / **Deny**, **Stop** interrupts the turn, and the context size shows under the messages. It runs `claude -p` in stream-json mode with the same CLAUDE.md, skills and login as the terminal. The domain is agent-neutral (`AgentChatRepository`), so another agent is a new datasource and repository.
- **Terminals**: a panel docked on the right (Ctrl+` or the terminal icon at the bottom of the rail), with tabs. **Ask Claude** opens `claude -r --model claude-opus-5-5` (pick a conversation to resume, or start a new one) in this repo, to state rules. On a project's page, **Ask Claude here** and **Open terminal here** open one in that project's folder (for the refactors Claude pointed out). Sessions keep running while you navigate or hide the panel; drag its left edge to resize. Select with the mouse (double-click for a word): output pauses while text is selected, so Claude's redraws don't move it, and resumes when you copy, type or press **Resume**. Copy/paste/select all with Ctrl+Shift+C / V / A or right-click. The wheel scrolls Claude's full-screen view too. The terminal itself is the `app_terminal` package (`packages/app_terminal/README.md`).

## Structure

```
lib/src/
  domain/     entities, repository contracts, failures, Environment
  external/   TrackerDatasource (tracker/ JSON), HarnessDatasource (harness files + git), repositories
  ui/         shell (rail), projects, project_detail, rules, rule_detail, splash
packages/     app_assets, app_design_system, app_l10n, app_terminal, custom_go_router, error_handler_with_result
tracker/      the ledger Claude writes
.claude/      harness-rule and harness-sync skills
```

```bash
flutter analyze
flutter test
flutter test integration_test -d linux
cd packages/app_l10n && flutter gen-l10n
```
