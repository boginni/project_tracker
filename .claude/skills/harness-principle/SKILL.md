---
name: harness-principle
description: Record, refine or remove a principle, one idea the main CLAUDE.md is built on ("enums always end with Enum", "I'm thinking about banning late fields", "drop the enum principle"), extract the principles behind a CLAUDE.md, improve how one is written, or check whether the main CLAUDE.md is aligned with them ("is CLAUDE.md in line with the principles?"). Use when the user states or asks about a principle. Principles never change a harness.
---

# Principles

A **principle** (`tracker/principles/<id>/principle.json`, format in `tracker/README.md`) is a source the main `CLAUDE.md` is backed by. Principles are still in development: they are **not** part of the harness. Only the alignment check (`tracker/alignments/`, started from the app) reads them; proposals, syncs, other skills and harness files never cite them. So:

- Record only. Never edit a `CLAUDE.md` or any harness file because of a principle, and never visit projects.
- The user usually manages them in the app (Principles tab); do the same from the terminal when asked.

**Write it as `tracker/principles/WRITING.md` says.** Read it before writing or rewriting any principle: the tone (plain, something the user can agree with at a glance, never a contract), what each field holds (`title`, `statement`, `explanation`, `implementation`, `exceptions`) and how long it is. When asked to improve how a principle is written, write `suggestion.json` as that file describes instead of editing `principle.json`.

**Recording one.** Next `NNNN-kebab-slug` id. `statement`: the user's words, verbatim (later refinements appended on new lines, prefixed with the date). `explanation`: why it exists, what goes wrong without it (markdown, a short paragraph). `implementation`: where the main `CLAUDE.md` already reflects it, the section and the quoted lines, or empty if it doesn't yet. `exceptions`: when it's fine not to follow it, if the user named any. `status`: `inactive` when the user is still thinking about it, otherwise `active`. Put it in the group (`tracker/principles/groups.json`) it fits, or leave `group` empty; set `importance` (0–100) only when the user says how much it matters, otherwise leave the default 50. If it refines an existing principle, update that one.

**Extracting the principles behind a CLAUDE.md.** Read the whole file. A principle is the idea several rules follow from, not a rule restated: group the rules by the idea behind them (usually 10–20 for a full harness). For each, write `title`, `explanation` and `implementation` plainly (above), `statement` empty, `status` `active`, a `group` (create groups with a one-line description when none fits) and an `importance` guess. Always include the well-known foundations the file rests on (e.g. Clean Architecture, SOLID, design patterns, clean code). Skip ideas that are already recorded.

**Alignment checks.** "Is CLAUDE.md in line with the principles?" Usually started from the app (Principles tab, **Check alignment**). In the terminal: create the run exactly as `tracker/README.md` describes, then follow `tracker/alignments/PROCEDURE.md`. Report only; a finding that should change CLAUDE.md becomes a proposal (`.claude/skills/harness-proposal`) when the user asks.

**Removing one.** Delete its folder when asked; alignment results that name it are left as they are.
