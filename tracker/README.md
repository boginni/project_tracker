# tracker/

The ledger shared by Claude (who writes it) and the Project Tracker app (which reads it and refreshes live).
Hand-editing is fine; keep the shapes below.

```
tracker/
  projects.json                       tracked projects (layer 3)
  setups/<id>/setup.json              a setup: a template project whose CLAUDE.md is the main harness (layer 1)
  groups/<id>/group.json              a group of projects that follows one setup (layer 2)
  groups/<id>/CLAUDE.md               the group's harness layer, on top of its setup
  rules/<id>/rule.json                one rule the user stated
  rules/<id>/reports/<target>.json    what happened to that rule in one project or layer
  proposals/<id>/proposal.md          a change proposal: a document explaining a harness change (before, after, why)
  proposals/<id>/proposal.json        its status, scope and links
  proposals/<id>/fixes/<project>.json the fix requested from one project and its outcome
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

A project's harness = its setup's harness + its group's layer + what is specific to the project, merged by Claude (never a blind overwrite; see `.claude/skills/harness-sync`). Never nest deeper than this.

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

```json
{
  "projects": [
    { "name": "music_lib", "path": "/home/me/StudioProjects/music_lib", "addedAt": "...", "group": "music", "harnessVersion": "05c0ff5da605406e27fb392856835513c05ed4b9" },
    { "name": "gamerpg", "path": "/home/me/StudioProjects/gamerpg", "addedAt": "...", "setup": "app_template" }
  ]
}
```

- `name` is the folder name and is unique; reports are keyed by it.
- `group` or `setup` (one of them, or neither): the layer the project follows. With `group`, the setup is the group's.
- `harnessVersion`: the harness version (a commit hash in `harness_history/`) the project was last brought in line with. Set it only with `dart run tool/harness_history.dart mark-synced <project>` (or by applying a preview in the app); the app clears it when the parent changes. The app no longer shows it as a status: what a project lacks is judged from its diff with its base and a preview (below).
- `runDevice` (optional): the `flutter run -d` device for this project, overriding `settings.json`.

## settings.json

`{ "runDevice": "linux" }`: the default device for **Run** (written by the app).

## previews/<name>/ (a harness update preview)

The app's **Preview update** creates it and opens Claude in the project, which writes every harness file it would change, complete, under `files/` at its relative path (`files/CLAUDE.md`, `files/.claude/skills/x/SKILL.md`), without touching the project, then overwrites `preview.json`:

```json
{ "status": "done", "summary": "What changes and why", "updatedAt": "..." }
```

`status`: `requested` (written by the app), `done` or `failed`. **Apply** copies `files/` into the project, sets its `harnessVersion` to the history head and deletes the preview; **Discard** deletes it.

## Harness history (`../harness_history/`)

A git repository next to `tracker/`, ignored by this repo. Every setup's template harness files, every group's `CLAUDE.md` and every project's harness files are mirrored into `setups/<id>/`, `groups/<id>/` and `projects/<name>/`; edits show as pending changes until committed as a version, from the app's **Versions** tab or `dart run tool/harness_history.dart commit "<message>"`. The first snapshot is committed automatically.

## proposals/<id>/

A **change proposal** is a document the user (or Claude) wrote to explain a harness change: what the text said before, what it should say, and why the old text went wrong. It is the long-form record behind a change; a rule is the short form. `<id>` is `NNNN-kebab-slug`, numbered like rules. The app's **Add proposal** imports a `.md` file; when the user pastes or points to one and asks to store it, Claude copies it **verbatim** to `proposal.md` and writes `proposal.json`.

```json
{
  "id": "0001-state-and-widget-variables",
  "title": "Change proposal: state and widget variables",
  "status": "open",
  "createdAt": "2026-12-06T00:00:00.000",
  "scope": { "kind": "setup", "id": "app_template" },
  "rule": "0003-store-holds-controllers",
  "version": "<harness_history commit hash>"
}
```

- `status`: `open` (not applied yet), `applied` (its layer, i.e. the scope's setup template or group `CLAUDE.md`, now says it) or `rejected`. Unknown values read as `open`.
- `scope`: the layer it targets, like a rule's. Projects in scope are listed first in the app, but any project can take the fix.
- `rule`, `version` (optional): the rule it became, and the harness version that applied it to its layer. Only `proposal.md` is required: a missing `proposal.json` reads as an open proposal titled after the first `# ` heading.

### fixes/<project>.json

Projects take a proposal's fix one by one, from the app: the user ticks projects, picks a mode for each and starts one Claude agent per project, in that project's folder. The app writes the file as `requested`; the agent overwrites it when done.

```json
{ "project": "violin_app", "mode": "harness", "status": "done", "summary": "CLAUDE.md updated; 3 dialogs hold their controllers, noted in docs/harness/pending-fixes.md", "updatedAt": "..." }
```

- `mode`: `harness` (update the project's harness only, and record the code that would benefit from the fix in the project's `docs/harness/pending-fixes.md`) or `refactor` (update the harness, then refactor the code and verify with the analyzer and tests).
- `status`: `requested`, `done` or `failed` (unknown values read as `failed`).

## projects/<name>/ (a project's work)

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

## rules/<id>/rule.json

`<id>` is `NNNN-kebab-slug`, numbered after the highest existing one (`0001-enum-file-suffix`).

```json
{
  "id": "0001-enum-file-suffix",
  "title": "Enum files end with _enum",
  "statement": "when using enums, I want the file name to always end with _enum",
  "interpretation": "Every Dart file that declares an enum is named <name>_enum.dart ...",
  "createdAt": "2026-12-05T10:00:00.000",
  "scope": { "kind": "group", "id": "music" }
}
```

`scope` is optional: `{ "kind": "all" }` (default), `{ "kind": "setup", "id": "app_template" }` (that setup's harness, its groups and every project under it) or `{ "kind": "group", "id": "music" }` (that group's layer and its projects). Only projects in scope are pending.

`statement` is the user's words, verbatim (append later refinements on new lines, prefixed with the date).

## rules/<id>/reports/<target>.json

`<target>` is a project name, or a layer: `@setup.<id>` (the setup's template CLAUDE.md) or `@group.<id>` (the group's CLAUDE.md). Same shape for both.

```json
{
  "project": "music_lib",
  "status": "applied",
  "summary": "One line on what was done, or why not.",
  "changes": [
    { "file": "CLAUDE.md", "description": "Added the naming rule under Code style." }
  ],
  "refactor": {
    "needed": true,
    "summary": "4 enums live in files without the suffix.",
    "affectedFiles": 4,
    "examples": ["lib/src/domain/instrument.dart"],
    "suggestion": "Rename the files and fix imports; mechanical, low risk."
  },
  "updatedAt": "2026-12-05T10:05:00.000"
}
```

- `status`: `applied` (harness changed), `already_covered` (harness already said it), `not_applicable` (the rule's subject can't occur in this project), `failed` (couldn't finish; `summary` says why).
- `refactor`: omit it, or set `"needed": false`, when existing code already complies.
- A tracked project with no report for a rule shows as **pending**.
