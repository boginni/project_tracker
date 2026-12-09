# How to write a principle

A principle is one idea the main CLAUDE.md is built on. The person reading it should be able to agree or disagree after one quick read, without having to decode it. Every agent that writes or rewrites a principle follows this page.

## The tone

- **Write like you're explaining it to a colleague.** Short sentences, everyday words, active voice. "Screens never talk to files directly", not "The presentation layer shall not perform I/O operations."
- **No contract language.** Avoid "must", "shall", "non-negotiable", "under no circumstances", "it is mandatory". Say what we do and why.
- **One idea per principle.** If you need "and also" to explain it, it is probably two principles.
- **Name technical terms only when they help,** and explain them in the same sentence the first time ("a store, the object that holds what a screen shows").
- **Concrete beats abstract.** One real example ("a form's typed text survives switching tabs") says more than a general rule.
- **No filler.** Cut "it is important to note that", "in order to", "basically".
- **Don't oversell.** No "always leads to better code". Say what it buys and what it costs.

## The fields

`tracker/principles/<id>/principle.json`. Each field has one job:

| Field | What goes in it | Length |
| --- | --- | --- |
| `title` | The idea itself, as a plain sentence or short phrase. Reads well on its own in a list. "Constructors only set things up", not "Constructor Logic Policy". | Under 10 words |
| `statement` | What the user said, in their words. Keep it as they wrote it; fix only typos. Leave it empty if they didn't state it. | As given |
| `explanation` | Why we do this: the problem it prevents and what it makes easy. One short paragraph, two at most. Markdown. | 2 to 6 sentences |
| `implementation` | Where the main CLAUDE.md reflects it: the section names in bold and the gist of each line, or a short quote. If CLAUDE.md doesn't reflect it yet, say "Not in CLAUDE.md yet." | 1 to 4 lines |
| `exceptions` | When it's fine not to follow it, and how to tell. Concrete cases ("a dialog with one screen has no sealed state"). Leave it empty if there are none worth naming. | 0 to 4 bullets |
| `group` | The id of a group in `groups.json` it belongs with. | — |
| `importance` | 0 to 100: how much it hurts when it's broken. 80+ breaks the architecture or the user's trust; 40 to 60 is a strong habit; under 30 is taste. | — |

Leave `id`, `status` and `createdAt` as they are.

## Checking your text

Before writing it down, read each field again and ask:
1. Could someone agree with it after one read?
2. Does each field do only its own job (no "why" inside `implementation`, no examples of CLAUDE.md inside `explanation`)?
3. Does it read like the other principles? Look at two or three of them for tone and length.
4. Is anything invented? Only say CLAUDE.md reflects something if you found it there.

## Suggesting improvements

When an agent is asked to improve how a principle is written, it never edits `principle.json`. It writes `tracker/principles/<id>/suggestion.json` with the same fields (`title`, `statement`, `explanation`, `implementation`, `exceptions`) plus `summary`: one or two plain sentences on what changed and why. The user applies or discards it from the app.

- Keep the meaning. Improving the writing doesn't change what the principle says; if the idea itself looks wrong, keep it and say so in `summary`.
- Keep `statement` as the user wrote it.
- If a field is already good, copy it unchanged.
