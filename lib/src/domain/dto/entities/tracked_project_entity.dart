class TrackedProjectEntity {
  final String name;
  final String path;
  final DateTime? addedAt;
  final String? setupId;
  final String? groupId;
  final String? harnessVersion;
  final String? runDevice;

  const TrackedProjectEntity({
    required this.name,
    required this.path,
    this.addedAt,
    this.setupId,
    this.groupId,
    this.harnessVersion,
    this.runDevice,
  });

  TrackedProjectEntity withParent({String? setupId, String? groupId}) {
    return TrackedProjectEntity(
      name: name,
      path: path,
      addedAt: addedAt,
      setupId: setupId,
      groupId: groupId,
      runDevice: runDevice,
    );
  }

  TrackedProjectEntity withRunDevice(String? runDevice) {
    return TrackedProjectEntity(
      name: name,
      path: path,
      addedAt: addedAt,
      setupId: setupId,
      groupId: groupId,
      harnessVersion: harnessVersion,
      runDevice: runDevice,
    );
  }

  TrackedProjectEntity withHarnessVersion(String? harnessVersion) {
    return TrackedProjectEntity(
      name: name,
      path: path,
      addedAt: addedAt,
      setupId: setupId,
      groupId: groupId,
      harnessVersion: harnessVersion,
      runDevice: runDevice,
    );
  }
}
