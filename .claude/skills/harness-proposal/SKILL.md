---
name: harness-proposal
description: Store, write, refine (validate, find examples, expand to the template) or apply a harness change proposal, the long-form plan behind a change to the main harness. Use when the user pastes or points to a proposal, asks to refine or expand a draft, or asks to apply a proposal to its layer.
---

# Proposals

Ledger format: `tracker/README.md`. A **proposal** (`tracker/proposals/<id>/`) is a plan for one harness change: before, after and why. Its finished shape is `tracker/proposals/TEMPLATE.md`; read it before writing or expanding one. Statuses: `draft` → `open` → `applied` / `rejected`.

Principles (`tracker/principles/`) are not part of this: never read, cite or create them from a proposal.

## Store one

The user pastes or points to a `.md` and asks to store it: copy it **verbatim** to `tracker/proposals/<id>/proposal.md` (next `NNNN-kebab-slug`) and write `proposal.json` with its scope, status `open`. Don't apply it unless asked.

## Refine a draft

The app's **Refine with Claude** asks for this, naming the file. The user wrote a rough idea; turn it into a finished proposal without losing what they meant.

1. Read the draft, `TEMPLATE.md`, the main harness in its scope (each setup's template `CLAUDE.md`, or the group's `CLAUDE.md`), and the two or three most recent proposals: match their tone, depth and structure.
2. **Validate it**: does the harness already say it, or the opposite? Would it hold in the tracked projects? Say so plainly in the chat; if it's wrong-headed, say why before expanding anything.
3. **Find real examples** in the tracked projects (`tracker/projects.json`): code that breaks the idea today and what it cost, and code that already follows it. Cite paths.
4. **Expand** `proposal.md` to the template: exact *Before* (quoted from the harness), *After* (the exact new text), *Why*. Keep the user's words where they are precise.
5. Update `proposal.json` (`title`, `scope`). Leave `status` as `draft`; the user marks it ready.

## Apply one to its layer

Scope `all`: every setup's template `CLAUDE.md`; `setup`: that one; `group`: that group's `CLAUDE.md` only. Read the whole file first; put the *After* text where the *Before* was, in that file's voice, and use the *Why* as the guide to wording and to what to remove (lists that read as licences, contradicting notes). Keep `TEMPLATE:` placeholders intact. Run `dart run tool/harness_history.dart status` before, then commit a version (`dart run tool/harness_history.dart commit "<proposal id>: <title>"`), set the proposal's `status` to `applied` and `version` to that hash. Never commit inside the templates or projects.

Projects take a proposal one by one from the app (one agent per project, writing `fixes/<project>.json`); visit them yourself only if the user asks.
