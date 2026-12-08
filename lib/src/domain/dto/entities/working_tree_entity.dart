import 'working_tree_file_entity.dart';

class WorkingTreeEntity {
  final String branch;
  final int ahead;
  final int behind;
  final List<WorkingTreeFileEntity> files;

  const WorkingTreeEntity({
    required this.branch,
    this.ahead = 0,
    this.behind = 0,
    this.files = const [],
  });

  bool get isClean => files.isEmpty && ahead == 0;
}
