import 'harness_file_diff_entity.dart';
import 'tracked_project_entity.dart';
import 'working_tree_entity.dart';

class ProjectChangesEntity {
  final TrackedProjectEntity project;
  final WorkingTreeEntity? workingTree;
  final List<HarnessFileDiffEntity> diffs;
  final List<String> untrackedPaths;

  const ProjectChangesEntity({
    required this.project,
    this.workingTree,
    this.diffs = const [],
    this.untrackedPaths = const [],
  });

  bool get hasChanges => diffs.isNotEmpty || untrackedPaths.isNotEmpty;
}
