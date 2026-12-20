import 'package:feature_git/feature_git.dart';

import 'affected_project_entity.dart';
import 'harness_version_entity.dart';

class HarnessVersionDetailEntity {
  final HarnessVersionEntity version;
  final List<FileDiffEntity> diffs;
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
      if (affected.hasThisVersion == false && affected.isDirectChange == false)
        affected,
  ];
}
