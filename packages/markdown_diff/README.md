# markdown_diff

Line diffs of markdown documents for Flutter: a Myers line differ, folding of unchanged lines, and a side-by-side view that either renders each markdown line or shows its source, with the changed part of a modified line highlighted. Built to be copied into another project as is; extracted from vaibe_brainstorm's timeline.

| Piece | What it does |
| --- | --- |
| `MyersTextDiffer` (`TextDiffer`) | Diffs two texts line by line into `DiffRow`s (`equal`, `added`, `removed`, `modified`), with line numbers on both sides. A run of deletions followed by insertions is paired into `modified` rows. |
| `DiffStats.fromRows` | Counts of added, removed and modified lines. |
| `foldUnchanged` | Collapses long runs of unchanged rows into `FoldRow`s, keeping 3 lines of context; expanded folds are passed in by id. |
| `inlineChange` | Splits a modified pair into prefix, changed part and suffix, to emphasise the change. |
| `MarkdownSplitDiffView` | The side-by-side view: Rendered / Source switch, "Changes only", stats, optional column titles and extra toolbar actions. It does not scroll by itself; put it in a scroll view. |
| `MarkdownDiffController` | The view's state (rendered or source, changes only, expanded folds). Keep it where the state must survive (a store), not in the widget. |
| `UnifiedDiffLine`, `FoldLine` | Building blocks for a single-column diff. |
| `MarkdownLine`, `CodeLines`, `inlineSpans` | Renders one markdown line without its markers (headings, lists, quotes, tables, emphasis, links, code). |
| `MarkdownDiffColors` | A `ThemeExtension`; without one, `light` or `dark` is picked from the theme brightness. |
| `MarkdownDiffLabels` | The view's texts, English by default; pass translated ones. |
| `ScrollSyncGroup` | Keeps several scroll views at the same relative position. |

```dart
final controller = MarkdownDiffController();

SingleChildScrollView(
  child: MarkdownSplitDiffView(
    oldText: current,
    newText: suggested,
    controller: controller,
    oldTitle: 'Current',
    newTitle: 'Suggested',
  ),
);
```
