class ProjectGroupEntity {
  final String id;
  final String name;
  final String setupId;
  final String directory;
  final DateTime? createdAt;

  const ProjectGroupEntity({
    required this.id,
    required this.name,
    required this.setupId,
    required this.directory,
    this.createdAt,
  });

  String get claudeMdPath => '$directory/CLAUDE.md';
}
