import 'diff_row_entity.dart';
import 'diff_row_type_enum.dart';

sealed class DisplayRowEntity {
  const DisplayRowEntity();
}

class LineRowEntity extends DisplayRowEntity {
  const LineRowEntity(this.row);
  final DiffRowEntity row;
}

class FoldRowEntity extends DisplayRowEntity {
  const FoldRowEntity(this.hidden, this.id);
  final List<DiffRowEntity> hidden;

  final int id;
}

List<DisplayRowEntity> foldUnchanged(
  List<DiffRowEntity> rows, {
  int context = 3,
  Set<int> expanded = const {},
}) {
  final result = <DisplayRowEntity>[];
  var start = 0;

  while (start < rows.length) {
    if (rows[start].type != DiffRowTypeEnum.equal) {
      result.add(LineRowEntity(rows[start++]));
      continue;
    }

    var end = start;

    while (end < rows.length && rows[end].type == DiffRowTypeEnum.equal) {
      end++;
    }

    final run = rows.sublist(start, end);
    final keepHead = start == 0 ? 0 : context;
    final keepTail = end == rows.length ? 0 : context;

    if (run.length > keepHead + keepTail + 1 &&
        expanded.contains(start) == false) {
      result.addAll(run.take(keepHead).map(LineRowEntity.new));
      result.add(
        FoldRowEntity(run.sublist(keepHead, run.length - keepTail), start),
      );
      result.addAll(run.skip(run.length - keepTail).map(LineRowEntity.new));
    } else {
      result.addAll(run.map(LineRowEntity.new));
    }

    start = end;
  }

  return result;
}
