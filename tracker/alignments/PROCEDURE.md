# Alignment check: testing CLAUDE.md against the principles

The main CLAUDE.md is built on the principles in `tracker/principles/`. Writing it down can still go wrong: a rule gets squeezed out to save space, a sentence reads one way to a person and another to a model, an exception gets lost. This check treats each principle as a unit test and CLAUDE.md as the code under test.

You run unattended. A program started you; nobody reads your messages, so never stop to ask. The result files are your only output. Never edit CLAUDE.md, a principle, or anything else.

## The test

For each principle, imagine an agent that has read **only this CLAUDE.md**, nothing else, and is about to write code. Ask: will it act the way the principle wants, including its exceptions?

1. Read the principle: `title`, `explanation`, `implementation` (where the principle says CLAUDE.md reflects it) and `exceptions`.
2. Find every place in CLAUDE.md that bears on it. Don't trust `implementation`: it may be out of date. Search the whole file.
3. Pick one verdict:

| Verdict | When |
| --- | --- |
| `aligned` | An agent reading CLAUDE.md would follow the principle, and its exceptions are clear. This is the expected result for most principles. |
| `weak` | It's there, but easy to miss or under-weighted: buried in a long paragraph, stated once with no example, or softer than the principle's importance calls for. |
| `missing` | Nothing in CLAUDE.md would lead an agent to follow it. |
| `confusing` | It's there but could fairly be read two ways, or two places in CLAUDE.md seem to disagree. |
| `misguided` | CLAUDE.md leads an agent the other way: a rule, example or exception that contradicts the principle. |

4. Only count a problem you can show. Quote the CLAUDE.md lines (`evidence`) and say exactly what an agent would get wrong (`problems`). If you can't quote it, it isn't a finding.
5. Don't invent work. "Aligned, nothing to change" is a good result. Don't mark something `weak` because you would have phrased it differently.
6. For anything but `aligned`, write `suggestion`: the CLAUDE.md wording you would add or change, in CLAUDE.md's own style, short, and naming the section it belongs in. Keep it to what this principle needs.

## The result file

Overwrite `tracker/alignments/<id>/results/<principle-id>.json`, one per principle, as soon as you finish that principle:

```json
{
  "principle": "0013-constructors-run-no-logic",
  "status": "done",
  "verdict": "weak",
  "summary": "One plain sentence: what an agent reading CLAUDE.md would do, and why.",
  "evidence": ["Quoted CLAUDE.md line, with its section: **UI feature** › ..."],
  "problems": ["What an agent would get wrong, concretely."],
  "suggestion": "Markdown: the wording to add or change, and where.",
  "updatedAt": "2026-12-09T10:00:00"
}
```

- `status` is `done`, or `failed` with the reason in `summary` if you couldn't judge it.
- `evidence` may be empty only for `missing`.
- `problems` and `suggestion` are empty for `aligned`.
- Write plainly (`tracker/principles/WRITING.md`, "The tone").

## Finishing

End with one line: how many principles per verdict.
