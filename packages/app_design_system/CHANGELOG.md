## 0.0.1

- `CodeDiffLine` is `CodeDiffLineEntity`.
- `SliverCodeDiffWidget`: the same diff as `CodeDiffWidget`, as a sliver that builds only the lines on screen; `CodeDiffLineWidget` is the shared line.
- `BytesImage`: a `MemoryImage` that equals another with the same bytes, so images rebuilt from fresh byte arrays hit the image cache instead of being decoded again.
- `StatusChipWidget` and `StatusTone`: a small colored label for statuses.
- `CodeDiffWidget`, `CodeDiffLine` and `CodeDiffLineType`: a unified diff, colored per line.
