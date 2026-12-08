import '../../../domain/dto/entities/diff_line_entity.dart';
import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/enums/diff_line_kind_enum.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';

abstract final class GitDiffModel {
  static List<HarnessFileDiffEntity> parse(String output) {
    final files = <HarnessFileDiffEntity>[];
    String? path;
    var kind = FileChangeKindEnum.modified;
    var lines = <DiffLineEntity>[];
    var inHunks = false;

    void flush() {
      if (path case final path?) {
        files.add(HarnessFileDiffEntity(path: path, kind: kind, lines: lines));
      }
    }

    for (final line in output.split('\n')) {
      if (line.startsWith('diff --git ')) {
        flush();
        final match = RegExp(r'^diff --git a/(.*) b/(.*)$').firstMatch(line);
        path = match?.group(2) ?? line.substring(11);
        kind = FileChangeKindEnum.modified;
        lines = [];
        inHunks = false;
      } else if (!inHunks && line.startsWith('new file mode')) {
        kind = FileChangeKindEnum.added;
      } else if (!inHunks && line.startsWith('deleted file mode')) {
        kind = FileChangeKindEnum.deleted;
      } else if (line.startsWith('@@')) {
        inHunks = true;
        lines.add(DiffLineEntity(kind: DiffLineKindEnum.hunk, text: line));
      } else if (inHunks && line.startsWith('+')) {
        lines.add(
          DiffLineEntity(kind: DiffLineKindEnum.added, text: line.substring(1)),
        );
      } else if (inHunks && line.startsWith('-')) {
        lines.add(
          DiffLineEntity(
            kind: DiffLineKindEnum.removed,
            text: line.substring(1),
          ),
        );
      } else if (inHunks && line.startsWith(' ')) {
        lines.add(
          DiffLineEntity(
            kind: DiffLineKindEnum.context,
            text: line.substring(1),
          ),
        );
      }
    }

    flush();

    return files;
  }
}
