import 'affected_project_entity.dart';
import 'harness_file_diff_entity.dart';
import 'harness_version_entity.dart';

class HarnessVersionDetailEntity {
  final HarnessVersionEntity version;
  final List<HarnessFileDiffEntity> diffs;
  final List<AffectedProjectEntity> affectedProjects;
  final String historyDirectory;

  const HarnessVersionDetailEntity({
    required this.version,
    required this.diffs,
    required this.affectedProjects,
    required this.historyDirectory,
  });

  List<AffectedProjectEntity> get behindProjects => [
    for (final affected in affectedProjects)
      if (!affected.hasThisVersion && !affected.isDirectChange) affected,
  ];
}
