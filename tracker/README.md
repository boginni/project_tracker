# tracker/

The ledger shared by Claude (who writes it) and the Project Tracker app (which reads it and refreshes live).
Hand-editing is fine; keep the shapes below.

```
tracker/
  projects.json                       tracked projects (layer 3)
  setups/<id>/setup.json              a setup: a template project whose CLAUDE.md is the main harness (layer 1)
  groups/<id>/group.json              a group of projects that follows one setup (layer 2)
  groups/<id>/CLAUDE.md               the group's harness layer, on top of its setup
  principles/<id>/principle.json      a principle the main CLAUDE.md is built on (written in the app; only the alignment check reads it)
  principles/<id>/suggestion.json     an agent's suggested rewrite of that principle, until the user applies or discards it
  principles/groups.json              the groups principles are sorted into
  principles/WRITING.md               how every principle is written; agents improving one follow it
  alignments/PROCEDURE.md             how an alignment check judges CLAUDE.md against the principles
  alignments/<id>/alignment.json      one alignment check: the setup whose CLAUDE.md is tested, and the principles
  alignments/<id>/results/<principle>.json  that principle's verdict
  proposals/TEMPLATE.md               the shape a finished proposal must have (read by the agent that writes or refines one)
  proposals/<id>/proposal.md          a change proposal: a document explaining a harness change (before, after, why)
  proposals/<id>/proposal.json        its status, scope and links
  proposals/<id>/fixes/<project>.json the fix requested from one project and its outcome
  syncs/PROCEDURE.md                  what every sync agent does and the report format (agents read it)
  syncs/<id>/sync.json                a sync run: its mode, targets and the harness version it checked against
  syncs/<id>/reports/<project>.json   one project's result: verdict, coverage, deviations, refactor
  syncs/<id>/claude_md/<project>.md   the project's CLAUDE.md as the agent suggests it, aligned with its base
  workspaces/PRODUCT_OWNER.md         what a workspace's product owner agent does (also TECH_LEAD.md, DEVELOPER.md)
  workspaces/<id>/workspace.json      a workspace: projects that deliver work together, and how much its developers are told
  workspaces/<id>/GOALS.md, CONSTRAINTS.md   what every agent of the workspace works towards and within
  workspaces/<id>/stories/<id>/       one story on the workspace's board: story.json, story.md, plan.md, tasks/<id>.json
  projects/<name>/goals.md            the project's goals (markdown, edited in the app; agents read it before each task)
  projects/<name>/reminders.json      the user's reminders for the project
  projects/<name>/tasks/<id>.json     one task: written by the app, finished by the agent that ran it
```

## Harness layers (at most three)

```
setup  (template project: its CLAUDE.md and .claude/ are the main harness; new projects are copied from it)
 └─ group  (tracker/groups/<id>/CLAUDE.md: only what the group adds)
     └─ project
 └─ project  (a project may also follow a setup directly)
```

Each project's `CLAUDE.md` stands alone (it never mentions its layers) and holds much the layers don't: its own features, rules and known flaws. Layers are where shared rules start; Claude carries each new or changed one into the projects, adapted to each (never a blind overwrite; see `.claude/skills/harness-sync`). Never nest deeper than this.

## setups/<id>/setup.json

```json
{ "id": "app_template", "name": "app_template", "template": "/home/me/StudioProjects/app_template", "createdAt": "..." }
```

`id` is the template's folder name. The setup's harness lives in the template itself: `<template>/CLAUDE.md` and `<template>/.claude/`.

## groups/<id>/group.json

```json
{ "id": "music", "name": "music", "setup": "app_template", "createdAt": "..." }
```

Claude started in `groups/<id>/` with `--add-dir` for every member is a **group session** (the app's "Ask Claude with the whole group").

## projects.json

A `path` (and a setup's `template`) under the home folder is written as `~/…`, so the same file works on every computer; read it as the home folder.

```json
{
  "projects": [
    { "name": "music_lib", "path": "~/StudioProjects/music_lib", "addedAt": "...", "group": "music", "harnessVersion": "05c0ff5da605406e27fb392856835513c05ed4b9" },
    { "name": "gamerpg", "path": "~/StudioProjects/gamerpg", "addedAt": "...", "setup": "app_template" }
  ]
}
```

- `name` is the folder name and is unique; reports are keyed by it.
- `group` or `setup` (one of them, or neither): the layer the project follows. With `group`, the setup is the group's.
- `harnessVersion`: the harness version (a commit hash in `harness_history/`) the project was last brought in line with. Set it only with `dart run tool/harness_history.dart mark-synced <project>` (or by applying a preview in the app); the app clears it when the parent changes. The app no longer shows it as a status: what a project lacks is judged from its diff with its base and a preview (below).
- `runDevice` (optional): the `flutter run -d` device for this project, overriding `settings.json`.
- `runOptions` (optional): run configurations saved in the app, like Android Studio's, each `{ "name": "Server", "kind": "dart", "workingDirectory": "server", "entryPoint": "bin/server.dart", "envFile": ".env", "arguments": "--port 8080" }`. `kind` is `flutter` (`flutter run -d <device> -t <entryPoint> --dart-define-from-file=<envFile>`), `dart` (`dart run`, the env lines set as environment variables), `python` (`python3`, the env file loaded into the environment) `shell` (`command` as written) or `group` (`{ "name": "Servers", "kind": "group", "members": ["Api", "Worker"] }`: runs the named options together, each in its own run); a missing or unknown `kind` reads as `shell`. `workingDirectory` is from the project's folder, and `entryPoint` / `envFile` from it (a path that only exists from the project's folder, as options saved before `workingDirectory` wrote them, is read from there). The command runs in `workingDirectory`, or, when it is empty, in the closest folder above the entry point holding a `pubspec.yaml` (Python: `pyproject.toml`, `requirements.txt`, `setup.py`), else the project's folder. Empty fields are left out. The agents page's Run menu runs, runs again and stops them. Without `runOptions` the project gets a predefined one, not saved until the user saves the list: `Flutter` for a Flutter app, `Dart` for a Dart-only package, on `lib/main.dart` / `bin/main.dart` (or the first entry point found) with `.env` if there is one; an empty list means the user removed them all.
- `setupSteps` (optional): the commands that set the project up after it is cloned, in order, each `{ "command": "dart run build_runner build", "workingDirectory": "packages/app_data" }` (`workingDirectory` is from the project's folder and is left out when empty). They run in one terminal and stop at the first that fails. Missing: a Dart or Flutter project gets default ones, worked out from its pubspecs each time (`pub get`, `flutter gen-l10n` where there is a `l10n.yaml`, `build_runner` where it is a dependency; in the project and in `packages/*`); an empty list means none.

## settings.json

`{ "runDevice": "linux", "chatPermissionMode": "auto" }`, written by the app, which keeps the keys it doesn't change:

- `runDevice`: the default device for **Run**.
- `themeMode` (`system`, `light`, `dark`) and `language` (`en`, `pt`; missing follows the system): the app's look, set on the **Settings** page.
- `chatPermissionMode`: `ask` (the default) or `auto`, how new chats and Claude terminals start (agents the app starts with a task always run in `auto`). Set on the **Settings** page, and saved whenever a chat switches auto mode or you answer **Always allow**.
- `openProjects` and `openGroups`: the project names and group ids open on the agents page (the **Open** button on a project's or group's page). A group's card chats in its folder, `tracker/groups/<id>/`, with every member attached.
- `lockedProjects`: project names that can't be selected on the projects page.

## mcp/ (the MCP server's own files)

Written by the MCP page (`ui/mcp/`, through `feature_mcp`) and read by `bin/project_tracker_mcp.dart` each time an agent connects. Each file is optional: without it the program's default is used.
- `instructions.md`: what agents read when they connect, as edited in the app.
- `guide.md`: what `get_guide` answers, as edited in the app.
- `hidden_tools.json`: a JSON list of tool names agents aren't offered.
- `activity.jsonl`: one JSON line per session start and per tool call, cut to the last 2000 lines; ignored by git.

## color_schemes.json

Written by the color schemes tab: `{ "schemes": [...], "recipes": [...] }`.
- A scheme: `{ "id", "name", "seed": "#006D38", "recipeId", "seeds": { "<palette>": "#RRGGBB" }, "light": { "<role>": "#RRGGBB" }, "dark": {...} }`; `seeds` holds the scheme's own seeds for the palettes its recipe grows from their own seed (a missing one takes the recipe's); `light` / `dark` hold only the roles picked by hand, the rest grow from the seeds by the recipe.
- A recipe (the user's; the built-in ones, `flutter-tonal-spot` (what `ColorScheme.fromSeed` does) and `calm-feed`, aren't saved, nor are the built-in schemes `flutter-default` and `calm-feed`): `{ "id", "name", "palettes": { "<palette>": { "source": "seedHue", "hue": 0, "chroma": 36, "seed": "#875200" } }, "roles": { "<role>": { "palette": "primary", "light": 40, "dark": 80 } } }`. Palettes are `primary`, `secondary`, `tertiary`, `neutral`, `neutralVariant`, `error`. `source` is `seedHue` (`hue` is added to the scheme's seed hue, at `chroma`), `fixedHue` (`hue` is the hue) or `ownSeed` (the palette takes the hue and chroma of the scheme's seed for it, else of `seed`, written only for this source). Files from before `source` have `"followsSeedHue": true / false` instead, read as `seedHue` / `fixedHue`. Tones go from 0 (black) to 100 (white). A missing palette or role falls back to the built-in recipe's.

## agent_sessions.json

`{ "sessions": [{ "id": "<the agent's session id>", "name": "music · Sync", "startedAt": "..." }] }`, appended by the app each time it starts an agent with a task. The project page lists these sessions under **Agent runs**, apart from the user's own conversations. Their names in Claude Code start with `[agent]`.

## chats/ (the chats' own history)

Written by the app through `feature_agent`'s `AgentChatHistoryRepository`, one pair per chat, keyed by its session id; ignored by git.
- `<session id>.json`: the chat's record, `{ "sessionId", "providerId": "claude", "model", "name", "workingDirectory", "startedAt", "updatedAt" }`. `name` is what the user renamed it to, empty otherwise.
- `<session id>.jsonl`: what the chat showed, one event per line (`started`, `user`, `text`, `tool_use`, `tool_result`, `turn_finished`); streaming text and permission prompts aren't kept. A resumed chat replays it a page at a time; a chat started before this existed replays the agent's own transcript once, which is then saved here.

## previews/<name>/ (a harness update preview)

The app's **Preview update** creates it and opens Claude in the project, which writes every harness file it would change, complete, under `files/` at its relative path (`files/CLAUDE.md`, `files/.claude/skills/x/SKILL.md`), without touching the project, then overwrites `preview.json`:

```json
{ "status": "done", "summary": "What changes and why", "updatedAt": "..." }
```

`status`: `requested` (written by the app), `done` or `failed`. **Apply** copies `files/` into the project, sets its `harnessVersion` to the history head and deletes the preview; **Discard** deletes it.

## Harness history (`../harness_history/`)

A git repository next to `tracker/`, ignored by this repo. Every setup's template harness files, every group's `CLAUDE.md` and every project's harness files are mirrored into `setups/<id>/`, `groups/<id>/` and `projects/<name>/`; edits show as pending changes until committed as a version, from the app's **Versions** tab or `dart run tool/harness_history.dart commit "<message>"`. The first snapshot is committed automatically.

## proposals/<id>/

A **change proposal** is a document the user (or Claude) wrote to explain a harness change: what the text said before, what it should say, and why the old text went wrong. It is the long-form plan behind a change. `<id>` is `NNNN-kebab-slug`, numbered after the highest existing one. Three ways in:

- **Write a proposal** (app): creates `proposal.md` with only a `# <title>` heading and the date, and `proposal.json` with status `draft`. The user writes the idea in the app's editor (which saves `proposal.md`, and the `title` from its first `# ` heading).
- **Refine with Claude** (app, drafts only): opens a chat asking Claude to validate the draft, find examples in the tracked projects and expand it to `proposals/TEMPLATE.md`, keeping the latest proposals' style (`.claude/skills/harness-proposal`). Claude rewrites `proposal.md`, may set `title` and `scope`, and leaves `status` as `draft`. **Mark as ready** sets it to `open`.
- **Import a file** (app) copies a `.md` as an `open` proposal; when the user pastes or points to one and asks to store it, Claude copies it **verbatim** to `proposal.md` and writes `proposal.json`.

```json
{
  "id": "0001-state-and-widget-variables",
  "title": "Change proposal: state and widget variables",
  "status": "open",
  "createdAt": "2026-12-06T00:00:00.000",
  "scope": { "kind": "setup", "id": "app_template" },
  "version": "<harness_history commit hash>"
}
```

- `status`: `draft` (being written; no fixes yet), `open` (ready, not applied yet), `applied` (its layer, i.e. the scope's setup template or group `CLAUDE.md`, now says it) or `rejected`. Unknown values read as `open`.
- `scope`: the layer it targets: `{ "kind": "all" }` (default), `{ "kind": "setup", "id": "app_template" }` or `{ "kind": "group", "id": "music" }`. Projects in scope are listed first in the app, but any project can take the fix.
- `version` (optional): the harness version that applied it to its layer. Only `proposal.md` is required: a missing `proposal.json` reads as an open proposal titled after the first `# ` heading.

### fixes/<project>.json

Projects take a proposal's fix one by one, from the app: the user ticks projects, picks a mode for each and starts one Claude agent per project, in that project's folder. The app writes the file as `requested`; the agent overwrites it when done.

```json
{ "project": "violin_app", "mode": "harness", "status": "done", "summary": "CLAUDE.md updated; 3 dialogs hold their controllers, noted in docs/harness/pending-fixes.md", "updatedAt": "..." }
```

- `mode`: `harness` (update the project's harness only, and record the code that would benefit from the fix in the project's `docs/harness/pending-fixes.md`) or `refactor` (update the harness, then refactor the code and verify with the analyzer and tests).
- `status`: `requested`, `done` or `failed` (unknown values read as `failed`).

## syncs/<id>/ (a harness sync)

A **sync** checks whether each project's code respects its own `CLAUDE.md`: never the template's or the group's, and gaps the file already names are not deviations. It works like a proposal's fixes (pick projects, one agent each, a result per project), but where a proposal is a plan for one change, a sync checks the code against the whole guide. The app's **New sync** writes `sync.json` and a `requested` report per project, then starts one Claude agent per target: a project (in its folder) or a whole group (one agent in `groups/<id>/` with every selected member attached; slower, but it sees the group as a whole). Agents run unattended and in auto mode (nobody answers their questions); each follows `syncs/PROCEDURE.md` and overwrites its projects' reports. The procedure treats "in line, nothing to fix" as the expected outcome and counts a deviation only with a quoted guide line and files as evidence, so re-running a sync doesn't manufacture work. Results are kept: the user can start refactors from them later.

`<id>` is `NNNN-<mode>-<date>` (`0003-audit-2026-12-08`).

```json
{
  "id": "0003-audit-2026-12-08",
  "mode": "audit",
  "createdAt": "2026-12-08T09:00:00.000",
  "version": "<harness_history head when it started>",
  "targets": [
    { "kind": "group", "id": "music", "projects": ["violin_app", "music_lib"], "sessionId": "<uuid>" },
    { "kind": "project", "id": "gamerpg", "projects": ["gamerpg"], "sessionId": "<uuid>" }
  ]
}
```

- `mode`: `audit` (**Report only**: check and write the report; refactor later from it) or `refactor` (**Check and fix**: check and fix in one pass, uncommitted, which reads the code once and costs less than a report followed by a refactor). A sync never touches harness files.
- `sessionId` (written by the app): the Claude session the target's agent was started with (`--session-id`). While a report is still `requested`, the app checks that session in `~/.claude`: working, waiting (alive but idle), ended (a transcript but no live process: it stopped before writing its report), or never started (no trace two minutes after the start). Targets without one (older runs) read as not running.

### syncs/<id>/reports/<project>.json

Format and judgement rules: `syncs/PROCEDURE.md`. In short: `status` (`requested`, `done`, `failed`; unknown values read as `failed`), `verdict` (`in_line`, `drifting`, `out_of_line`; unknown reads as none), `summary`, `deviations` (`title`, `severity`: `fine` / `minor` / `major`, unknown reads as `minor`; `rule`: the guide text it breaks, quoted; `description`, `examples`, `fixed`), `coverage` (one entry per section of the project's `CLAUDE.md`: `section`, `result`: `followed` / `deviates` / `not_applicable` / `not_checked`, unknown reads as `not_checked`; `note`), `refactor` (as in the procedure), `claudeMdSummary` (what the suggested `CLAUDE.md` changes and why), `claudeMdStatus` (`pending`, `applied`, `discarded`; written by the app), `updatedAt`.

**Suggested CLAUDE.md.** Every sync agent also writes `syncs/<id>/claude_md/<project>.md`: the project's complete `CLAUDE.md` with what changed in its setup and group brought in and adapted, the project's own text kept, and no mention of the template, group or tracker. It never writes the project's `CLAUDE.md` itself. The sync page shows it as a diff against the current file; **Apply** writes it to the project, marks the project synced at the sync's `version` and sets `claudeMdStatus` to `applied`; **Discard** sets `discarded`.

**Refactor from a sync.** The app's **Refactor N projects** sets `refactorStatus` to `requested` in each chosen report and starts one agent per project, briefed by its report. The agent fixes `major` deviations (and cheap `minor` ones), leaves `fine` ones alone, verifies with the project's analyzer and tests, and then writes only `refactorStatus` (`done` or `failed`), `refactorSummary` and `updatedAt`. It never commits.

## workspaces/ (delivery boards)

A **workspace** is a set of projects that deliver work together (an app and its server, a library and its users), with written goals and constraints so agents don't make obscure decisions or do the bare minimum. It is not a harness layer: a project can be in a group and a workspace, and needn't be tracked or a Flutter app. Work goes on a kanban board as **stories**, through three agents, each following its procedure here:

1. The user adds a story (title and request). **Send to the PO** starts the product owner, which writes `story.md` (user story, acceptance criteria, scope, assumptions) and sets the stage to `story_review`.
2. The user approves it, or asks for changes: the PO's own session is restored with the feedback.
3. Approving starts the tech lead, which writes `plan.md` (approach and the contracts between projects) and one task per project in `tasks/`, with dependencies, and sets `plan_review`. The user approves or asks for changes the same way.
4. Approving the plan sets `building`. The app (whatever page is open) starts each task whose dependencies are finished (`to_test` or `done`), at most 3 developers per workspace at a time. A developer changes only its project and its task file; when something outside its project stops it, it sets `blocked` and writes what it `needs`, and the user's answer restores its session.
5. When every task is `to_test`, the user tests and marks the story done.

PO and tech lead start in the workspace folder with every project attached (read only); a developer starts in its project with the workspace folder attached (`developerContext: full`) or only its story's `tasks/` folder (`brief`: it gets nothing but the instructions the tech lead wrote).

```json
// workspaces/todo-lab/workspace.json
{ "name": "Todo lab", "developerContext": "full", "createdAt": "...",
  "projects": [ { "name": "todo_server", "path": "/home/me/StudioProjects/todo_lab/todo_server" } ] }

// stories/0001-complete-todos/story.json (written by the app, except "stage", which the PO and the tech lead set when they finish)
{ "title": "Complete todos", "request": "...", "stage": "story_review", "feedback": "",
  "productOwnerSessionId": "<uuid>", "techLeadSessionId": "<uuid>", "createdAt": "...", "updatedAt": "..." }

// stories/0001-complete-todos/tasks/0001-todo_server-done-endpoint.json (written by the tech lead; the developer writes status, summary, howToTest, needs)
{ "project": "todo_server", "title": "...", "instructions": "...", "dependsOn": [], "status": "todo",
  "sessionId": "<uuid>", "summary": "", "howToTest": "", "needs": "" }
```

- Story ids are `NNNN-slug`. `stage`: `backlog`, `refining` (PO working), `story_review`, `planning` (tech lead working), `plan_review`, `building` or `done`; unknown values read as `backlog`. The board's *To test* column is a `building` story whose tasks are all finished.
- Task `status`: `todo`, `running` (`sessionId` is its developer's session), `blocked`, `to_test`, `done` or `failed`; a missing status reads as `todo`, an unknown one as `failed`.
- Agents never commit.

## projects/<name>/ (a project's activity)

Not shown in the app for now (tasks, goals and reminders are hidden); the format stays for when they come back. Written by the app, except a task's outcome, which the agent running it writes.

```json
// reminders.json
{ "reminders": [ { "id": "1765...", "text": "Test the export on Android", "dueAt": "2026-12-09T00:00:00.000", "done": false, "createdAt": "..." } ] }

// tasks/0003-fix-the-tuner.json
{ "id": "0003-fix-the-tuner", "title": "Fix the tuner", "description": "", "status": "to_test", "sessionId": "<uuid>",
  "summary": "What changed, what is left", "howToTest": "Steps for the user to check it by hand", "createdAt": "...", "updatedAt": "..." }
```

- Task ids are `NNNN-kebab-slug`, numbered per project. `status`: `todo`, `running` (an agent has it; `sessionId` is its Claude session, started with `--session-id` so it can be resumed), `to_test` (the agent finished and wrote `summary` and `howToTest`) or `done` (the user tested it). Unknown values read as `todo`.
- An agent finishing a task overwrites only `status`, `summary`, `howToTest` and `updatedAt`, and never commits.

## principles/<id>/principle.json

A **principle** is one idea the main `CLAUDE.md` is built on: the source it is backed by. Principles are still in development: they are created and edited in the app (Principles tab) and they are **not** part of the harness. Only the alignment check (below) reads them; don't reference them from proposals, syncs or harness files.

`<id>` is `NNNN-kebab-slug`, numbered after the highest existing one.

```json
{
  "id": "0001-enum-suffix",
  "title": "Enums end with Enum",
  "statement": "enums will always have the sufix enum, like, ColorModeEnum",
  "explanation": "Why the principle exists: what goes wrong without it, what it buys. Markdown.",
  "implementation": "Where CLAUDE.md reflects it: section and quoted lines. Markdown.",
  "exceptions": "When it is fine not to follow it. Markdown, often a few bullets; empty when there are none.",
  "status": "active",
  "createdAt": "2026-12-06T00:00:00.000",
  "group": "easy-to-read",
  "importance": 40
}
```

- **Write it as `principles/WRITING.md` says**: plainly, for the user to agree with at a glance, each field doing only its own job. No legal or contract tone.
- **Improve writing** (a button on a principle's page) starts an unattended agent that follows `WRITING.md` and writes `principles/<id>/suggestion.json`: the same text fields plus `summary` (what changed and why). It never edits `principle.json`. The page shows the suggestion as a diff; **Apply** copies its non-empty fields into `principle.json` (`exceptions` as given) and deletes it, **Discard** deletes it.
- `statement`: the user's words, verbatim.
- `group`: a group id from `groups.json`, or missing/empty for none (an unknown id reads as none).
- `importance`: 0–100 (default 50). The app shows a label: up to 20 *Nice to have*, 40 *Helpful*, 60 *Important*, 80 *Very important*, above that *Essential*.
- `status`: `active` or `inactive` (still being analysed). Unknown values read as `active`.

`principles/groups.json` lists the groups, in display order:

```json
{ "groups": [ { "id": "foundations", "title": "Foundations", "description": "What these principles have in common, in a sentence or two." } ] }
```

Deleting a group leaves its principles in place, without a group.

## alignments/<id>/

An **alignment check** tests the main CLAUDE.md against the principles, like unit tests: each active principle is a test case, and the question is whether an agent that read only that CLAUDE.md would act the way the principle wants, exceptions included. It is report-only: nothing edits CLAUDE.md. **Check alignment** on the Principles tab shows exactly what the agent gets, then writes the run and starts one unattended agent following `alignments/PROCEDURE.md`.

`alignment.json`: `id` (`NNNN-<setup>-<date>`), `setup` (the setup whose `CLAUDE.md` is tested; the oldest setup unless the user picks another), `claudeMd` (its path), `version` (`harness_history` head when it started), `createdAt`, `principles` (the active principle ids, most important first), `sessionId` (the agent's Claude session, checked the same way as a sync target's while results are still `requested`).

`results/<principle>.json`: `principle`, `status` (`requested`, `done`, `failed`; unknown reads as `failed`), `verdict` (`aligned`, `weak`, `missing`, `confusing`, `misguided`; unknown reads as none), `summary`, `evidence` (quoted CLAUDE.md lines), `problems`, `suggestion` (the CLAUDE.md wording to add or change, markdown), `updatedAt`. The Principles tab shows the latest check's verdict on each principle.
