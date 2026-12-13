import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../domain/dto/enums/file_change_kind_enum.dart';
import 'git_datasource.dart';

const _missingFile = '/dev/null';

class HarnessComparisonDatasource {
  final GitDatasource gitDatasource;

  const HarnessComparisonDatasource(this.gitDatasource);

  Future<List<HarnessFileDiffEntity>> compare({
    required Map<String, String> fromByRelativePath,
    required Map<String, String> toByRelativePath,
  }) async {
    final paths = {
      ...fromByRelativePath.keys,
      ...toByRelativePath.keys,
    }.toList()..sort();

    final differences = <HarnessFileDiffEntity>[];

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
        HarnessFileDiffEntity(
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
