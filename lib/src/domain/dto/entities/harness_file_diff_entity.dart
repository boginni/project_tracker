import '../enums/diff_line_kind_enum.dart';
import '../enums/file_change_kind_enum.dart';
import 'diff_line_entity.dart';

class HarnessFileDiffEntity {
  final String path;
  final FileChangeKindEnum kind;
  final List<DiffLineEntity> lines;

  const HarnessFileDiffEntity({
    required this.path,
    required this.kind,
    required this.lines,
  });

  int get addedLines =>
      lines.where((line) => line.kind == DiffLineKindEnum.added).length;

  int get removedLines =>
      lines.where((line) => line.kind == DiffLineKindEnum.removed).length;
}
