import 'package:feature_git/feature_git.dart';

import 'harness_version_entity.dart';

class HarnessHistoryEntity {
  final List<FileDiffEntity> pendingChanges;
  final List<HarnessVersionEntity> versions;

  const HarnessHistoryEntity({
    required this.pendingChanges,
    required this.versions,
  });
}
