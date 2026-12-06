---
name: harness-rule
description: Propagate a convention the user states in natural language ("when using enums, the file name must end with _enum", "stop using doc comments in controllers", "drop the enum rule") to the harness of every tracked project, recording a report per project and pointing out refactors. Use whenever the user states, refines or retracts a rule about how their projects should be written, rather than a change to this app's code.
---

# Propagate a harness rule

The user talks naturally. Your job is to turn what they said into the right harness change in **each** tracked project, decided from that project's own context, and to record what you did in `tracker/` (format: `tracker/README.md`). The Project Tracker app shows those records live.

"Harness" means what steers Claude in a project: `CLAUDE.md` (root, and `packages/*/CLAUDE.md`), `AGENTS.md`, `.claude/` (skills, commands, agents, `settings.json` hooks) and `analysis_options.yaml`.

## 0. Change proposals

When the user brings a **change proposal** (a document with before, after and why, e.g. a pasted `.md`) and asks to store it, copy it verbatim to `tracker/proposals/<id>/proposal.md` and write `proposal.json` with its scope (format: `tracker/README.md`), status `open`. Don't apply it unless asked.

Applying a proposal **to its layer** = section 1b with the proposal's *After* as the new text and its *Why* as the guide to wording and to what to remove (lists that read as licences, contradicting gap notes). Then commit a harness version, set `status` to `applied` and `version` to that hash. Projects get it **per project** from the app (one agent per project, writing `fixes/<project>.json`); visit them yourself only if the user asks you to.

## 1. Pin the rule down

- Restate it in one or two sentences: what it covers, what it doesn't, examples of compliant and non-compliant code. If two readings would lead to different harness changes, ask the user **one** question before touching anything.
- If it refines or contradicts an existing rule in `tracker/rules/`, update that rule instead of creating a new one (append the new words to `statement` with the date, rewrite `interpretation`), then re-run every project.
- **Scope.** "For the music projects…" → `{"kind": "group", "id": "music"}`; "in projects from super_app_template…" → `{"kind": "setup", ...}`; otherwise all. If the scope is unclear, ask with the question above. Setups and groups: `tracker/setups/`, `tracker/groups/` (format: `tracker/README.md`).
- Write `tracker/rules/<id>/rule.json` first (`<id>` = next `NNNN-kebab-slug`, with `scope`), so the app shows every project in scope as pending while you work.

## 1b. Change the layers first

Projects inherit from their layers, so the rule goes **up** the tree before it goes down:

- scope `all`: every setup's template `CLAUDE.md` (each setup's `template` folder);
- scope `setup`: that setup's template `CLAUDE.md`;
- scope `group`: that group's `tracker/groups/<id>/CLAUDE.md` only (not the setup: other groups don't want it).

Same care as for a project (section 2, steps 1–4; templates keep their `TEMPLATE:` placeholders intact). Write a report per layer: `reports/@setup.<id>.json` / `reports/@group.<id>.json`. A rule that only fits one group never goes into a setup.

Before touching any layer, run `dart run tool/harness_history.dart status` and note which in-scope projects show **Outdated** in the app (their `harnessVersion` is behind their layers). After the layers are edited, commit them as a version: `dart run tool/harness_history.dart commit "<rule id>: <title>"`. When section 2 is done, commit again (`"<rule id>: applied to projects"`) and run `dart run tool/harness_history.dart mark-synced <project>...` for the projects that were in sync before, so the layer edit doesn't flag them Outdated. Leave out-of-sync projects alone; that's harness-sync's job.

## 2. Visit each project in scope (`tracker/projects.json`)

One at a time. A project is in scope when the rule is `all`, when its `group` is the scoped group, or when its setup (its own `setup`, or its group's) is the scoped setup. If the user asks for speed, hand each project to a subagent with the rule, this file and the report format. For each project:

1. **Read its harness first**, fully: `CLAUDE.md` and whatever it points to, `.claude/`, `analysis_options.yaml`. Note its language (some are Portuguese), structure, density and tone, and whether it is a template (`TEMPLATE:` markers): templates get the rule in their general sections, so new projects inherit it.
2. **Already covered?** If the harness already says it (in any wording), change nothing: `already_covered`. If it says something *close but different*, that is a conflict, not coverage.
3. **Applicable?** `not_applicable` only when the rule's subject can't occur there (a Dart naming rule in a project with no Dart). A project that simply has no enums yet still gets the rule: it guides future code.
4. **Decide the change**, as the project's own maintainer would:
   - Put it where it belongs: the section that already covers that topic (naming, code style, layers, tests), not appended at the end. Match that file's language, voice and bullet style; one or two lines, with a concrete example when it helps (`instrument_type_enum.dart`).
   - If existing harness text contradicts the rule, rewrite that text instead of leaving both. Say so in the report.
   - Add mechanical enforcement (an existing lint in `analysis_options.yaml`, a hook in `.claude/settings.json`, a skill) only when the user asked for enforcement, or when the rule is about workflow rather than code and prose clearly won't hold. Never add packages or dependencies.
   - Keep the project's other rules intact; don't tidy unrelated text.
5. **Measure the code, don't change it.** Search for existing violations (grep/glob; e.g. files declaring `enum` whose name doesn't end in `_enum.dart`, excluding generated files). If there are any, fill `refactor` with the count, up to 5 example paths, and a one-line suggestion including scope and risk. Never refactor code here; that waits for the user to ask.
6. **Write the report** `tracker/rules/<id>/reports/<project>.json` (format in `tracker/README.md`), right after finishing that project, so the app updates as you go. If something goes wrong (folder missing, file unreadable), write `failed` with the reason and move on.

Never commit, push, or touch anything outside each project's harness files. Leave the changes uncommitted for the user to review (the app flags them as Uncommitted).

## 3. Report back

End with a short table: project, status, what changed (file + where), refactor needed (count). Then list the refactors worth doing, most valuable first, phrased as something the user can say next ("refactor the enums in music_lib").

## Retracting a rule

"Drop the X rule": remove or revert the text this rule added in each project (the reports' `changes` say where), then delete `tracker/rules/<id>/`. Report what you removed.

## When the user then asks for a refactor

Work inside that project and follow **its** CLAUDE.md (verify with its analyzer and tests). Afterwards update its report: drop `refactor` (or set `"needed": false`) and note the refactor in `summary`.
