class WorkingTreeFileEntity {
  final String path;
  final String status;

  const WorkingTreeFileEntity({
    required this.path,
    required this.status,
  });

  bool get isUntracked => status == '??';
}
