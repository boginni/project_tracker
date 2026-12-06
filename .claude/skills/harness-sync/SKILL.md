---
name: harness-sync
description: Bring tracked projects up to date with their harness layers (setup → group → project) and with the rules in tracker/rules: merge an Outdated project with its setup and group CLAUDE.md, apply pending rules (e.g. a newly added project), retry failed ones, or re-check drift. Use when the user says "sync", "apply the setup", "apply pending rules", "check the harnesses", "add <project> to tracking / to the music group", or asks whether projects still follow the rules.
---

# Sync tracked projects with existing rules

Ledger format: `tracker/README.md`. Per-project procedure: `.claude/skills/harness-rule/SKILL.md`, section 2 (read it; apply it exactly as written there).

## Adding a project

"Track ~/StudioProjects/gamerpg": add it to `tracker/projects.json` (`name` = folder name, absolute `path`, `addedAt` now). Refuse duplicates by name or path. Then sync it.

## Layers: setup → group → project (max three)

Format: `tracker/README.md`. A project follows a `group` (whose setup applies) or a `setup` directly, or nothing. Moving a project ("put gamerpg in the music group") = edit its `group`/`setup` in `tracker/projects.json` and delete its `harnessVersion`, then sync it. Creating a setup or group: same files as the app writes (`setups/<id>/setup.json`; `groups/<id>/group.json` plus a short `CLAUDE.md`). Never create a group of groups.

## Syncing a project with its layers

Harness files are versioned in `harness_history/` (a git repo the app and `tool/harness_history.dart` keep: `setups/<id>/…`, `groups/<id>/…`, `projects/<name>/…` mirror every harness file). A project is **Outdated** when its `harnessVersion` is missing or older than a version that changed its setup or group. See what it missed with `git -C harness_history log --oneline <harnessVersion>..HEAD -- setups/<setup> groups/<group>` and `git -C harness_history show <hash>`. When the user asks to apply a given version, sync the listed projects with that change in mind. To sync it:

1. Read the setup's template `CLAUDE.md` and `.claude/`, the group's `CLAUDE.md`, then the project's harness.
2. Merge, as the project's maintainer would: the general rules come from the layers (wording may be adapted to the project's language and style); what is specific to the project stays (description, platforms, domain terms, legacy zones, config keys, domain rules, protected paths). Where the project contradicts a layer, the layer wins unless the project's text gives a reason; list each such case for the user instead of deciding silently when it is not obvious. Template-only text (`TEMPLATE:` placeholders, "this is a template") never lands in a project. Copy setup skills/settings in `.claude/` that the project lacks; don't delete project-only ones.
3. Count code that no longer complies, as harness-rule does; don't refactor.
4. Commit a version for what you changed (`dart run tool/harness_history.dart commit "sync <projects>"`), then `dart run tool/harness_history.dart mark-synced <project>...`. Never edit `harnessVersion` by hand and never commit inside the projects.
5. Report per project: what came from which layer, what project-specific text you kept, conflicts.

## Rules sync

1. Work out what's owed. For each rule in `tracker/rules/` (oldest first) and each tracked project:
   - no report and the project is in the rule's scope → **pending**: run the per-project procedure;
   - `failed` → retry it;
   - otherwise, only when the user asked to check drift: confirm the harness still says it (someone may have edited or regenerated it). If it doesn't, re-apply and note "re-applied after drift" in `summary`.
2. If the user named projects or rules, limit the work to those.
3. Rules apply in order; when a later rule refines an earlier one, the later wording wins.
4. End with the same table as harness-rule, plus anything that drifted.
