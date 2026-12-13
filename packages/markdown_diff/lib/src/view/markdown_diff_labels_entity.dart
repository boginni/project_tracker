class MarkdownDiffLabelsEntity {
  const MarkdownDiffLabelsEntity({
    this.rendered = 'Rendered',
    this.source = 'Source',
    this.changesOnly = 'Changes only',
    this.identical = 'Identical',
    this.emptyDocument = 'Empty document',
    this.unchangedLines = _unchangedLines,
  });

  final String rendered;
  final String source;
  final String changesOnly;
  final String identical;
  final String emptyDocument;
  final String Function(int count) unchangedLines;

  static String _unchangedLines(int count) => '⋯ $count unchanged lines';
}
