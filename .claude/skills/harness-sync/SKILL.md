---
name: harness-sync
description: Bring tracked projects' harness in line with their layers (setup → group → project), or check whether their code respects their CLAUDE.md: merge an Outdated project with its setup and group CLAUDE.md, run or explain a harness sync (each project's code checked against its guide, report only or check-and-fix, recorded in tracker/syncs), start refactors from a sync's results, add a project to tracking or move it to a group. Use when the user says "sync", "apply the setup", "check the harnesses", "are the projects still in line?", "refactor what the last sync found", "add <project> to tracking / to the music group".
---

# Sync tracked projects with the main harness

Ledger format: `tracker/README.md`. Principles (`tracker/principles/`) are not part of any of this: don't read or cite them here.

**Every project's `CLAUDE.md` stands alone.** It never mentions a template, a group or this tracker, and it holds a lot the layers don't: its own features, rules, exceptions, improvements and known flaws (smartpad, vaibe_piano, music_transcription and project_tracker all do). The layers are where shared rules are *born*; syncing means carrying a new or changed shared rule into each project, adapted to that project, never stamping the template over it.

## Adding a project

"Track ~/StudioProjects/gamerpg": add it to `tracker/projects.json` (`name` = folder name, absolute `path`, `addedAt` now). Refuse duplicates by name or path. Then offer a sync.

## Layers: setup → group → project (max three)

A project follows a `group` (whose setup applies) or a `setup` directly, or nothing. Moving a project ("put gamerpg in the music group") = edit its `group`/`setup` in `tracker/projects.json` and delete its `harnessVersion`, then merge it (below). Creating a setup or group: same files as the app writes (`setups/<id>/setup.json`; `groups/<id>/group.json` plus a short `CLAUDE.md`). Never create a group of groups.

## Merging a project with its layers

Harness files are versioned in `harness_history/` (a git repo the app and `tool/harness_history.dart` keep: `setups/<id>/…`, `groups/<id>/…`, `projects/<name>/…`). A project is **Outdated** when its `harnessVersion` is missing or older than a version that changed its setup or group. See what it missed with `git -C harness_history log --oneline <harnessVersion>..HEAD -- setups/<setup> groups/<group>` and `git -C harness_history show <hash>`.

1. Find what changed in the layers since the project's `harnessVersion` (the log and diffs above). Only those changes are carried over; with no `harnessVersion`, compare the layer with the project's file and carry over only the shared rules the project clearly lacks.
2. Read the project's whole harness and code layout, then adapt each change to it, as the project's maintainer would: use its names, examples, sections and vocabulary; place it where it fits; skip it when the project already says the same or deliberately does otherwise; adjust it when the project's own rules or known gaps make the plain version wrong. Never delete or rewrite what is specific to the project. The result must read as if written for that project alone: no references to the template, the group or the tracker, and no `TEMPLATE:` text. When a change conflicts with the project's own rules and the right call isn't obvious, leave the project's text and list the conflict for the user. Copy new setup skills/settings in `.claude/` only when they fit the project; never delete project-only ones.
3. Don't refactor code. If the user wants to know how far the code is, that is a sync (below).
4. Commit a version for what you changed (`dart run tool/harness_history.dart commit "sync <projects>"`), then `dart run tool/harness_history.dart mark-synced <project>...`. Never edit `harnessVersion` by hand and never commit inside the projects.
5. Report per project: each change carried over and how it was adapted, changes skipped and why, conflicts left for the user.

## Sync runs (`tracker/syncs/`)

A **sync** checks whether each project's code respects its own `CLAUDE.md` (never the template's or the group's); it works like a proposal's fixes, but instead of one planned change it checks the whole guide. Modes: `audit` (Report only) and `refactor` (Check and fix, in one pass). It never touches harness files. Every agent follows `tracker/syncs/PROCEDURE.md`, the single source of truth: agents run unattended in auto mode, never ask, treat "in line, nothing to fix" as the expected result, and count a deviation only with a quoted guide line and files.

- **The user normally starts syncs from the app** (Sync tab → New sync): it picks projects or whole groups, the mode, and shows a rough time estimate from each project's lines of code. You only read the results.
- **When asked in the terminal** ("audit the music projects"): write `tracker/syncs/<id>/sync.json` and a `requested` report per project exactly as the app would (`tracker/README.md`), then follow the procedure yourself, or, if the user asks for speed, hand each project to a subagent with the procedure's path and its report path.
- **Suggested CLAUDE.md**: each agent also writes `tracker/syncs/<id>/claude_md/<project>.md` (procedure section 4b), the project's file aligned with its base; the user applies or discards it from the sync page. In the terminal, apply it only when asked: copy it over the project's `CLAUDE.md`, mark the project synced (`tool/harness_history.dart`) and set the report's `claudeMdStatus` to `applied`.
- **Reading results** ("how did the last sync go?"): per verdict, sections marked `not_checked` in `coverage`, the `major` deviations, and deviations several projects share (the guide may be what should change: suggest a proposal, `.claude/skills/harness-proposal`, rather than refactoring them all).
- **Refactoring from a sync**: normally from the app (Refactor N projects). In the terminal, for each chosen project: set its report's `refactorStatus` to `requested`, then work inside that project following its own `CLAUDE.md`: fix the `major` deviations and cheap `minor` ones, leave `fine` and `fixed` ones, leave risky ones and say so, verify with its analyzer and tests, and write `refactorStatus` (`done` / `failed`), `refactorSummary` and `updatedAt`. Never commit.
