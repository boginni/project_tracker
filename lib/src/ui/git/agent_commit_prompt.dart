const agentCommitPrompt =
    'Commit the uncommitted work in this repository. Read git status and '
    'the diff; group clearly separate changes into separate commits, each '
    "with a short message in the style of this repository's history. "
    'Leave out anything that looks unintended (secrets, build output, '
    'stray files) and tell me what you left. Do not push. Keep your '
    'messages short.';
