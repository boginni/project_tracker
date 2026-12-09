import 'diff_row.dart';
import 'diff_row_type_enum.dart';

sealed class DisplayRow {
  const DisplayRow();
}

class LineRow extends DisplayRow {
  const LineRow(this.row);
  final DiffRow row;
}

class FoldRow extends DisplayRow {
  const FoldRow(this.hidden, this.id);
  final List<DiffRow> hidden;

  final int id;
}

List<DisplayRow> foldUnchanged(
  List<DiffRow> rows, {
  int context = 3,
  Set<int> expanded = const {},
}) {
  final result = <DisplayRow>[];
  var i = 0;
  while (i < rows.length) {
    if (rows[i].type != DiffRowTypeEnum.equal) {
      result.add(LineRow(rows[i++]));
      continue;
    }
    var j = i;
    while (j < rows.length && rows[j].type == DiffRowTypeEnum.equal) {
      j++;
    }
    final run = rows.sublist(i, j);
    final keepHead = i == 0 ? 0 : context;
    final keepTail = j == rows.length ? 0 : context;
    if (run.length > keepHead + keepTail + 1 && !expanded.contains(i)) {
      result.addAll(run.take(keepHead).map(LineRow.new));
      result.add(FoldRow(run.sublist(keepHead, run.length - keepTail), i));
      result.addAll(run.skip(run.length - keepTail).map(LineRow.new));
    } else {
      result.addAll(run.map(LineRow.new));
    }
    i = j;
  }
  return result;
}
