# New architecture_lints: how they went in project_tracker (2026-12-20)

All 14 new rules are listed in `analysis_options.yaml`, all `true` except `avoid_dart_io` (see below).
`dart analyze` went from 362 issues (old config) to 1078 with the new rules on, and is now at 704.
`flutter test` passes (app 206, `app_terminal` 43, `markdown_diff` 7). Nothing committed.
The worktree already had uncommitted changes (lock button, CLAUDE.md, tracker/) before this session; they were left alone.

## Fixed

| Rule | What was done |
| --- | --- |
| `blank_line_around_collection_for` | all 60 blank lines added |
| `avoid_map_entry_pattern` | all 9 rewritten (`.entries` with a named variable, `.key` / `.value`) |
| `avoid_nested_ternary` | all 17: if/else into a `final` local, a named local, or `switch (x) { _ when … }` |
| `avoid_if_wrapping_if` | the 1 case, turned into an early return |
| `avoid_negated_if` | 153 → 0. Mostly `x == false` (the lint's own fallback), `?.validate() != true` for the form checks |
| `name_what_it_is` | every report except setters and the copied xterm files: `entry` → `chatEntry` / `syncProject` / `proposalProject`, `key`/`value` → what they hold, bools → `isAllowed`, `shouldRemember`, `isEnabled`, `isOlder`, `isEmphasized`, `shouldUseCustomFont`, `shouldCheckSession(s)`… (including the public `AgentChatChannel.answerPermission` / `setAutoMode`, `TerminalSession.recallInput` and their tests) |
| `plain_collection_elements`, `max_two_plain_checks` | only where touched anyway (feature map, pubspec model, workspace task, projects list) |

## Lint problems found (worth fixing in `feature_support_lib`)

1. **`avoid_negated_if` suggests a wrong fix.** For `!(a ?? false)` the message says to write `a ?? false == false`,
   which Dart reads as `a ?? (false == false)`, so `a ?? true`: the opposite for null. The suggestion drops the
   parentheses. 13 of these were here (`!(formKey.currentState?.validate() ?? false)`, `!(isConfirmed ?? false)`).
   I applied the suggestions automatically at first, caught this, and rewrote all 13 to `!= true`. Anyone applying
   the suggestion by hand or by script gets a silent bug.
2. **`name_what_it_is` reports a setter's `value`** (143 reports here, e.g. `set isProcedureExpanded(bool value)`).
   The CHANGELOG says "fine as a setter's value", and `NamedVariableVisitor` computes `isOfSetter`, but
   `NameWhatItIs.checkParameter` never uses it. Looks like a bug; left the setters as they were.
3. **`name_what_it_is` and third-person bools**: `belongsToKnownGroup`, `inheritsChange`, `usesCustomFont` are
   reported because only `is/has/can/should/was/were/does/did/will/needs` count. Renamed them
   (`isInKnownGroup`, `doesInheritChange`, `shouldUseCustomFont`), but `usesX` / `belongsToX` read fine as questions;
   consider allowing a third-person verb.
4. **`name_what_it_is` vs. domain nouns**: in this app *entry* is a domain word (`ChatEntryEntity`,
   `AlignmentEntryEntity`), so `entry` isn't empty here. Renamed anyway (`chatEntry`, `alignmentEntry`).
5. **`MapEntry(:key, :value)` is reported twice**, by `name_what_it_is` and `avoid_map_entry_pattern`.
6. **`repository_takes_no_functions` fires on private helpers of the `Impl`** (`WorkspaceRepositoryImpl._handOn`,
   `_restored`: strategy callbacks, not values over time). The README says it checks the repository's methods; the
   interface is clean. Suggest checking only the interface / public methods. Left as is (4 reports).
7. **`data_store_holds_state` on a package's UI store**: `markdown_diff`'s `ScrollSyncStore` is a view store, but a
   package has no `lib/src/ui`, so the rule treats it as a data store (6 reports). Left as is.
8. **`doc_comment_shape` on generated code**: `packages/app_assets/lib/app_assets.dart` (`/// GENERATED CODE…`).
9. **`blank_line_after_brace` counts a collection literal's `};`** (`final a = {…};` then `final b`), although
   `blank_line_after_variables` allows variables back to back. Added the blank line, but the two rules disagree.

## Not done, needs a decision

- **`avoid_dart_io` (22 files) is set to `false`.** Following it means moving every datasource onto `platform_io`
  (`FileSystemDatasource`, `ProcessDatasource`, `BackgroundWorkDatasource`), plus DI, `McpDependencies`,
  `tool/harness_history.dart` and `app_terminal`'s PTY code (which needs `Process`/`Platform` directly). It also
  contradicts this project's CLAUDE.md ("`dart:io` … allowed only inside `external/` datasources"; `app_terminal`
  "holds the PTY code"). A refactor to decide on, not a lint pass. If yes, CLAUDE.md changes too.
- **`doc_comment_shape` (181)**: 148 are "reads like a comment". Following it means deleting or rewriting most `///`
  in the app, which CLAUDE.md currently allows "for something truly non-obvious". Deleting them would lose what they
  know, so I left them. One real finding: `usage_summary_format.dart:11` has a doc ("How long one of Claude's usage
  limits lasts.") sitting on `summarize`, so it was probably left behind when a constant moved.
- **`plain_collection_elements` (~140)**: 60 are collection `if (x case final y?) y`, idiomatic Dart. Many become
  null-aware elements (`'addedAt': ?addedAt?.toIso8601String()`), the rest need a filtered local. 76 are `if` inside
  a collection `for`. All doable, but each one is a small rewrite with its own judgement; not started.
- **`max_two_plain_checks` (~90)**: each needs a named local saying what is checked. Not started; good to do together
  with the item above, file by file.
- Old leftovers (`class_says_what`, `avoid_comments`, `avoid_records`, …) were already there and weren't touched.
- `test/scratch_tmp/` doesn't compile (it predates this session); not touched.
