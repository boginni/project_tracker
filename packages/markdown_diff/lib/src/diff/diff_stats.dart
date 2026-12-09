import 'diff_row.dart';
import 'diff_row_type_enum.dart';

class DiffStats {
  const DiffStats({
    required this.added,
    required this.removed,
    required this.modified,
  });

  final int added;
  final int removed;
  final int modified;

  bool get isEmpty => added == 0 && removed == 0 && modified == 0;

  factory DiffStats.fromRows(List<DiffRow> rows) {
    int count(DiffRowTypeEnum type) =>
        rows.where((row) => row.type == type).length;

    return DiffStats(
      added: count(DiffRowTypeEnum.added),
      removed: count(DiffRowTypeEnum.removed),
      modified: count(DiffRowTypeEnum.modified),
    );
  }
}
