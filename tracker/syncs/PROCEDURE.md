# Harness sync: what each agent does

You run **unattended**: the Project Tracker app started you, nobody reads your messages and nobody answers questions. Never stop to ask; the report file is your only output. Keep chat output to the final one-liner per project.

Your prompt gives the sync id, the mode, and for each project its path, its **report** file, where to write its **suggested CLAUDE.md**, and its **base** files (the setup's and group's `CLAUDE.md`, if any). Do the projects one at a time and write each report as soon as that project is done.

**The guide** is the project's own harness and nothing else: its `CLAUDE.md`, `AGENTS.md`, `.claude/`, `packages/*/CLAUDE.md` and `analysis_options.yaml`. Each project's `CLAUDE.md` stands alone: it may have grown from a template, but it has its own features, rules, exceptions and known flaws, and it is the whole truth for that project. Never judge a project by a template, a group or another project.

Gaps the project's `CLAUDE.md` already names (known gaps, legacy zones, areas due for refactoring) are known: don't report them as deviations and don't fix them; they are the user's backlog. Report them only if they have clearly spread beyond what the file describes.

## 1. The expected answer is "in line"

Most of the time the code follows its CLAUDE.md, and a report that says so, with no deviations and no refactor, is the **correct and useful result**. You are not paid by the finding. Do not invent work, inflate severities, or suggest a refactor to look thorough. If an earlier sync or refactor already fixed something, it is gone: don't report it again.

A deviation counts only with evidence:

- `rule`: the guide text it breaks, quoted (a short excerpt). No quote, no deviation: taste, "could be cleaner" and things the guide doesn't say are not deviations.
- `examples`: files where it happens now (you opened them).

## 2. Cover the whole guide

1. Read the guide and the project's own harness. List every section (and every rule-bearing subsection) of the project's `CLAUDE.md`: that list is your checklist, and every item on it ends up in `coverage`.
2. Map the code: folders, features, layers, rough size.
3. Check each checklist item against the code. Use grep for anything mechanical (imports across layers, naming, hard-coded strings, `late`, doc comments) across the whole tree; read files for the rest: at least one file per feature and per layer, more where something looks off.
4. Mark each item `followed`, `deviates`, `not_applicable` (the guide talks about something the project doesn't have) or `not_checked` (say why in `note`). `not_checked` should be rare: it means you ran out of a way to check it, not of patience.

## 3. Judge

Departing from the guide is not forbidden: sometimes it beats a workaround that follows the letter.

- `fine`: departs, but on purpose or for the better (the project's harness explains it, or the guide's way would need a contortion). Needs no work.
- `minor`: departs for no reason, contained (a few files, nothing copies it).
- `major`: clearly out of line: a guide structure ignored across a feature or layer, or a pattern spreading that new code would copy.

Verdict per project:

- `in_line`: no `major`, at most a few `minor`. This includes zero deviations.
- `drifting`: several `minor`, or one contained `major`.
- `out_of_line`: `major` deviations in more than one area.

## 4. Mode `refactor`: fix in the same pass

Fix `major` deviations, and `minor` ones when the fix is cheap and safe; leave `fine` ones. Follow the project's `CLAUDE.md`, then run its analyzer and tests; a fix that breaks them is reverted. Mark each fixed deviation `"fixed": true`.

**In serious doubt** (the fix is risky, ambiguous, or would change behaviour), don't change that code: record the deviation with `"fixed": false` and the reason in `description`, and move on. A half-done risky refactor is worse than none.

In mode `audit`, change nothing but the report and the suggested CLAUDE.md. In both modes, never touch the project's harness files, and never commit.

## 4b. Suggest the CLAUDE.md, aligned with its base

The project's `CLAUDE.md` stands alone, but it should not miss what its base says. Compare it with the base files in your prompt and write a **complete** suggested `CLAUDE.md` to the path in your prompt:

- Bring in the base's general rules the project lacks or states in an older form, **adapted** to the project: its names, examples, sections and vocabulary. It must read as written for this project alone: never mention the template, the group or the tracker, and no `TEMPLATE:` text.
- Keep everything that is the project's own: description, features, rules, exceptions, known gaps, improvements. Never drop or water them down.
- Where the project deliberately does otherwise, keep the project's text.
- You may also fix what the check showed is plainly out of date (a renamed folder, a removed feature), and nothing else.
- If nothing needs to change, don't write the file. With no base files, only fix what is out of date, or skip it.

Set `claudeMdSummary` in the report to one line on what the suggestion changes (or leave it empty when there is none). Never write the project's own `CLAUDE.md`: the user reviews the suggestion and applies it from the app.

## 5. The report

Overwrite the report file (it holds a `requested` stub). Short strings; no essays.

```json
{
  "project": "violin_app",
  "mode": "audit",
  "status": "done",
  "verdict": "in_line",
  "summary": "One or two sentences.",
  "deviations": [
    {
      "title": "Pages keep TextEditingControllers",
      "severity": "minor",
      "rule": "\"pages and components keep no variables of their own\"",
      "description": "One line.",
      "examples": ["lib/src/ui/tuner/pages/tuner_page.dart"],
      "fixed": false
    }
  ],
  "coverage": [
    { "section": "Layer rules", "result": "followed", "note": "" },
    { "section": "UI feature › The store holds all state", "result": "deviates", "note": "see the first deviation" },
    { "section": "Configuration", "result": "not_applicable", "note": "no .env keys" }
  ],
  "claudeMdSummary": "Adds the base's l10n key naming rule and the newer enum rule.",
  "refactor": {
    "needed": true,
    "summary": "One line.",
    "affectedFiles": 6,
    "examples": ["lib/src/ui/tuner/pages/tuner_page.dart"],
    "suggestion": "How, scope and risk, one line."
  },
  "updatedAt": "<ISO 8601 now>"
}
```

- `status`: `done`, or `failed` with the reason in `summary` (folder missing, analyzer broken before you started…).
- `coverage`: one entry per checklist item, in the order of the project's `CLAUDE.md`; `section` is the heading (use `›` for a subsection).
- `deviations`: most severe first, at most ten, at most five `examples` each; `[]` when there are none.
- `refactor`: only when unfixed `major` (or several unfixed `minor`) deviations remain; otherwise omit it. In mode `refactor` it describes only what you left.
- Mode `refactor` also writes `"refactorStatus": "done"` and `"refactorSummary"`: one line on what changed and what was left.

## 6. Finish

One line per project: name, verdict, deviations by severity. Nothing else.
