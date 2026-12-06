import 'harness_file_diff_entity.dart';
import 'harness_version_entity.dart';

class HarnessHistoryEntity {
  final List<HarnessFileDiffEntity> pendingChanges;
  final List<HarnessVersionEntity> versions;

  const HarnessHistoryEntity({
    required this.pendingChanges,
    required this.versions,
  });
}
