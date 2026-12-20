import 'package:feature_git/feature_git.dart';
import 'package:path/path.dart' as p;

const _missingFile = '/dev/null';

class HarnessComparisonDatasource {
  final GitDatasource gitDatasource;

  const HarnessComparisonDatasource(this.gitDatasource);

  Future<List<FileDiffEntity>> compare({
    required Map<String, String> fromByRelativePath,
    required Map<String, String> toByRelativePath,
  }) async {
    final paths = {
      ...fromByRelativePath.keys,
      ...toByRelativePath.keys,
    }.toList()..sort();

    final differences = <FileDiffEntity>[];

    for (final path in paths) {
      final oldFile = fromByRelativePath[path];
      final newFile = toByRelativePath[path];
      final diffs = await gitDatasource.diffFiles(
        oldFile ?? _missingFile,
        newFile ?? _missingFile,
      );

      if (diffs.isEmpty) {
        continue;
      }

      final FileChangeKindEnum kind;

      if (oldFile == null) {
        kind = FileChangeKindEnum.added;
      } else if (newFile == null) {
        kind = FileChangeKindEnum.deleted;
      } else {
        kind = FileChangeKindEnum.modified;
      }

      differences.add(
        FileDiffEntity(
          path: p.normalize(path),
          kind: kind,
          lines: [for (final diff in diffs) ...diff.lines],
        ),
      );
    }

    return differences;
  }
}
