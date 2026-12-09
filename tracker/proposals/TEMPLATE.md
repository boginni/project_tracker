<!--
The shape a finished proposal (proposal.md) must have. This file is for the agent
that writes or refines a proposal, not a form for the user: a draft can be a single
rough paragraph, and refining it turns it into this. Match the tone and depth of
the latest proposals in tracker/proposals/; plain, concrete English; no filler.
Everything between <angle brackets> is an instruction: replace it, don't keep it.
-->

# Change proposal: <what changes, in a few words, lower case after the colon>

**Date:** <YYYY-MM-DD the draft was started>
**Target:** <the layer and the exact place: "the template's `CLAUDE.md`, Required patterns → UI feature", or "the music group's `CLAUDE.md`, Code style">

## Before

<The current harness text, quoted exactly in a ```markdown block, with "..." for
the unchanged lines between the quoted parts. If the harness says nothing about
it, quote the closest lines and say "Nothing said ...">

## After

<The exact new text, in a ```markdown block, ready to paste: same section, same
voice, same bullet style and examples as the file it lands in. Only the lines
that change, with "..." for the rest.>

## Why

**The intent.** <What the harness is trying to achieve here: the idea behind the
text, in two to five sentences.>

**What went wrong.** <How agents (or people) read the old text and what they
built because of it. Name the words that misled them.>

**The cases that showed it.** <Real examples found in the tracked projects:
project, file path, what the code does and what it cost. Also one or two places
that already follow the new text, as models. At least two cases; say so plainly
if none exist yet and the change is preventive.>

**What the new lines change.** <Line by line where it isn't obvious: what each
new sentence rules in or out, and what was removed and why (lists that read as
licences, contradicting notes).>

<Optional, only when they exist:>

**Refinements.** <Later corrections from the user, each prefixed with its date
and quoting their words.>

**Known gaps after this change.** <Code in the template or projects that won't
follow the new text yet, so nobody copies it: paths and what's left.>
