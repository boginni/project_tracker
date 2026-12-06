class TrackedProjectEntity {
  final String name;
  final String path;
  final DateTime? addedAt;
  final String? setupId;
  final String? groupId;
  final DateTime? harnessSyncedAt;

  const TrackedProjectEntity({
    required this.name,
    required this.path,
    this.addedAt,
    this.setupId,
    this.groupId,
    this.harnessSyncedAt,
  });

  TrackedProjectEntity withParent({String? setupId, String? groupId}) {
    return TrackedProjectEntity(
      name: name,
      path: path,
      addedAt: addedAt,
      setupId: setupId,
      groupId: groupId,
    );
  }
}
