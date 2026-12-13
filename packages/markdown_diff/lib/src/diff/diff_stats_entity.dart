import 'diff_row_entity.dart';
import 'diff_row_type_enum.dart';

class DiffStatsEntity {
  const DiffStatsEntity({
    required this.added,
    required this.removed,
    required this.modified,
  });

  factory DiffStatsEntity.fromRows(List<DiffRowEntity> rows) => DiffStatsEntity(
    added: rows.where((row) => row.type == DiffRowTypeEnum.added).length,
    removed: rows.where((row) => row.type == DiffRowTypeEnum.removed).length,
    modified: rows.where((row) => row.type == DiffRowTypeEnum.modified).length,
  );

  final int added;
  final int removed;
  final int modified;

  bool get isEmpty => added == 0 && removed == 0 && modified == 0;
}
