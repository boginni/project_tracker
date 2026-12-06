import '../enums/diff_line_kind_enum.dart';
import '../enums/file_change_kind_enum.dart';
import 'diff_line_entity.dart';

class HarnessFileDiffEntity {
  final String path;
  final FileChangeKind kind;
  final List<DiffLineEntity> lines;

  const HarnessFileDiffEntity({
    required this.path,
    required this.kind,
    required this.lines,
  });

  int get addedLines =>
      lines.where((line) => line.kind == DiffLineKind.added).length;

  int get removedLines =>
      lines.where((line) => line.kind == DiffLineKind.removed).length;
}
