## 0.1.0

- Extracted from vaibe_brainstorm: `MyersTextDiffer`, `DiffRow` / `DiffRowTypeEnum`, `DiffStats`, `foldUnchanged`, `inlineChange`, `MarkdownLine` / `CodeLines` / `inlineSpans`, `UnifiedDiffLine`, `FoldLine`, `ScrollSyncGroup`.
- `MarkdownSplitDiffView`: the side-by-side view, now driven by a `MarkdownDiffController` instead of holding its own state, with `MarkdownDiffLabels` for translation and a non-scrolling layout so it can sit inside a page.
- `MarkdownDiffColors` falls back to light or dark colours when the theme has no extension; links use the theme's primary colour.
