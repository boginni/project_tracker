import 'dart:math' as math;

import 'diff_row_entity.dart';
import 'diff_row_type_enum.dart';
import 'edit_operation_enum.dart';
import 'text_diff_format.dart';

/// Myers' O(ND) line diff. Deletions followed by insertions are paired into
/// `modified` rows.
class MyersTextDiffFormat implements TextDiffFormat {
  const MyersTextDiffFormat();

  @override
  List<DiffRowEntity> diff(String oldText, String newText) {
    final oldLines = _linesOf(oldText);
    final newLines = _linesOf(newText);

    return _rowsOf(
      _shortestEdit(oldLines, newLines),
      oldLines: oldLines,
      newLines: newLines,
    );
  }

  static List<String> _linesOf(String text) {
    if (text.isEmpty) {
      return const [];
    }

    final lines = text.replaceAll('\r\n', '\n').split('\n');

    if (lines.last.isEmpty) {
      lines.removeLast();
    }

    return lines;
  }

  static List<EditOperationEnum> _shortestEdit(
    List<String> oldLines,
    List<String> newLines,
  ) {
    final maxEdits = oldLines.length + newLines.length;
    final offset = maxEdits + 1;
    final furthest = List<int>.filled(2 * maxEdits + 3, 0);
    final trace = <List<int>>[];

    for (var edits = 0; edits <= maxEdits; edits++) {
      trace.add(List.of(furthest));

      for (var diagonal = -edits; diagonal <= edits; diagonal += 2) {
        final isInsertion = _comesFromAbove(
          furthest,
          index: offset + diagonal,
          diagonal: diagonal,
          edits: edits,
        );
        var oldIndex = isInsertion
            ? furthest[offset + diagonal + 1]
            : furthest[offset + diagonal - 1] + 1;
        var newIndex = oldIndex - diagonal;

        while (oldIndex < oldLines.length &&
            newIndex < newLines.length &&
            oldLines[oldIndex] == newLines[newIndex]) {
          oldIndex++;
          newIndex++;
        }

        furthest[offset + diagonal] = oldIndex;

        if (oldIndex >= oldLines.length && newIndex >= newLines.length) {
          return _walkBack(
            trace,
            offset: offset,
            oldLength: oldLines.length,
            newLength: newLines.length,
          );
        }
      }
    }

    return const [];
  }

  static bool _comesFromAbove(
    List<int> furthest, {
    required int index,
    required int diagonal,
    required int edits,
  }) =>
      diagonal == -edits ||
      (diagonal != edits && furthest[index - 1] < furthest[index + 1]);

  static List<EditOperationEnum> _walkBack(
    List<List<int>> trace, {
    required int offset,
    required int oldLength,
    required int newLength,
  }) {
    final operations = <EditOperationEnum>[];
    var oldIndex = oldLength;
    var newIndex = newLength;

    for (var edits = trace.length - 1; edits >= 0; edits--) {
      final furthest = trace[edits];
      final diagonal = oldIndex - newIndex;
      final previousDiagonal =
          _comesFromAbove(
            furthest,
            index: offset + diagonal,
            diagonal: diagonal,
            edits: edits,
          )
          ? diagonal + 1
          : diagonal - 1;
      final previousOldIndex = furthest[offset + previousDiagonal];
      final previousNewIndex = previousOldIndex - previousDiagonal;

      while (oldIndex > previousOldIndex && newIndex > previousNewIndex) {
        operations.add(EditOperationEnum.equal);
        oldIndex--;
        newIndex--;
      }

      if (edits > 0) {
        if (oldIndex == previousOldIndex) {
          operations.add(EditOperationEnum.insert);
          newIndex--;
        } else {
          operations.add(EditOperationEnum.delete);
          oldIndex--;
        }
      }
    }

    return operations.reversed.toList();
  }

  static List<DiffRowEntity> _rowsOf(
    List<EditOperationEnum> operations, {
    required List<String> oldLines,
    required List<String> newLines,
  }) {
    final rows = <DiffRowEntity>[];
    final deleted = <DiffRowEntity>[];
    final inserted = <DiffRowEntity>[];
    var oldIndex = 0;
    var newIndex = 0;

    for (final operation in operations) {
      switch (operation) {
        case EditOperationEnum.equal:
          rows
            ..addAll(_pairedRows(deleted, inserted))
            ..add(
              DiffRowEntity(
                type: DiffRowTypeEnum.equal,
                left: oldLines[oldIndex],
                right: newLines[newIndex],
                leftNumber: ++oldIndex,
                rightNumber: ++newIndex,
              ),
            );
          deleted.clear();
          inserted.clear();
        case EditOperationEnum.delete:
          deleted.add(
            DiffRowEntity(
              type: DiffRowTypeEnum.removed,
              left: oldLines[oldIndex],
              leftNumber: ++oldIndex,
            ),
          );
        case EditOperationEnum.insert:
          inserted.add(
            DiffRowEntity(
              type: DiffRowTypeEnum.added,
              right: newLines[newIndex],
              rightNumber: ++newIndex,
            ),
          );
      }
    }

    return rows..addAll(_pairedRows(deleted, inserted));
  }

  static List<DiffRowEntity> _pairedRows(
    List<DiffRowEntity> deleted,
    List<DiffRowEntity> inserted,
  ) {
    final pairCount = math.min(deleted.length, inserted.length);

    return [
      for (var i = 0; i < pairCount; i++)
        DiffRowEntity(
          type: DiffRowTypeEnum.modified,
          left: deleted[i].left,
          right: inserted[i].right,
          leftNumber: deleted[i].leftNumber,
          rightNumber: inserted[i].rightNumber,
        ),

      ...deleted.skip(pairCount),
      ...inserted.skip(pairCount),
    ];
  }
}
