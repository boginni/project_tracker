class AlignmentRunEntity {
  final String id;
  final String setupId;
  final String claudeMdPath;
  final List<String> principleIds;
  final DateTime? createdAt;
  final String? version;
  final String? sessionId;

  const AlignmentRunEntity({
    required this.id,
    required this.setupId,
    required this.claudeMdPath,
    required this.principleIds,
    this.createdAt,
    this.version,
    this.sessionId,
  });
}
