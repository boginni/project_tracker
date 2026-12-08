import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../domain/dto/enums/file_change_kind_enum.dart';
import '../datasources/git_datasource.dart';

class BaseComparisonBuilder {
  final GitDatasource gitDatasource;

  const BaseComparisonBuilder(this.gitDatasource);

  static const _missing = '/dev/null';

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
      final from = fromByRelativePath[path];
      final to = toByRelativePath[path];
      final diffs = await gitDatasource.diffFiles(
        from ?? _missing,
        to ?? _missing,
      );

      if (diffs.isEmpty) {
        continue;
      }

      differences.add(
        HarnessFileDiffEntity(
          path: p.normalize(path),
          kind: from == null
              ? FileChangeKindEnum.added
              : to == null
              ? FileChangeKindEnum.deleted
              : FileChangeKindEnum.modified,
          lines: [for (final diff in diffs) ...diff.lines],
        ),
      );
    }

    return differences;
  }
}
