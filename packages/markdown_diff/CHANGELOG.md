## Unreleased

- **Breaking:** names follow `architecture_lints`: `MarkdownDiffController` → `MarkdownDiffStore`, `MarkdownDiffLabels` → `MarkdownDiffLabelsEntity`, `CodeLines` → `CodeLinesEntity`, `DiffStats` → `DiffStatsEntity`, `DiffRow` → `DiffRowEntity`, `MyersTextDiffer` → `MyersTextDiffFormat`, `TextDiffer` → `TextDiffFormat`, `MarkdownLine` → `MarkdownLineWidget`, `ScrollSyncGroup` → `ScrollSyncStore`, `UnifiedDiffLine` → `UnifiedDiffLineWidget`, `FoldLine` → `FoldLineWidget`, `FoldRow` → `FoldRowEntity`.
- `inlineChange` returns an `InlinePartsEntity` (`oldParts`, `newParts`) instead of a record; `CodeLinesEntity` has `oldNumbers` and `newNumbers`.
- `LineRow` and `DisplayRow` are `LineRowEntity` and `DisplayRowEntity`.
- The line diff no longer runs in `build`: `MarkdownDiffController.rowsFor` computes it once per pair of texts in an isolate and the view shows a progress indicator until it is ready.

## 0.1.0

- Extracted from vaibe_brainstorm: `MyersTextDiffer`, `DiffRow` / `DiffRowTypeEnum`, `DiffStats`, `foldUnchanged`, `inlineChange`, `MarkdownLine` / `CodeLines` / `inlineSpans`, `UnifiedDiffLine`, `FoldLine`, `ScrollSyncGroup`.
- `MarkdownSplitDiffView`: the side-by-side view, now driven by a `MarkdownDiffController` instead of holding its own state, with `MarkdownDiffLabels` for translation and a non-scrolling layout so it can sit inside a page.
- `MarkdownDiffColors` falls back to light or dark colours when the theme has no extension; links use the theme's primary colour.
