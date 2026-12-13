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

      differences.add(
        FileDiffEntity(
          path: p.normalize(path),
          kind: oldFile == null
              ? FileChangeKindEnum.added
              : newFile == null
              ? FileChangeKindEnum.deleted
              : FileChangeKindEnum.modified,
          lines: [for (final diff in diffs) ...diff.lines],
        ),
      );
    }

    return differences;
  }
}
