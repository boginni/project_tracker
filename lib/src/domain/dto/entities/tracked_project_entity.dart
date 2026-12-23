import 'run_option_entity.dart';

class TrackedProjectEntity {
  final String name;
  final String path;
  final DateTime? addedAt;
  final String? setupId;
  final String? groupId;
  final String? harnessVersion;
  final String? runDevice;

  /// Null until the user saves some: the project then gets the predefined ones.
  final List<RunOptionEntity>? runOptions;

  const TrackedProjectEntity({
    required this.name,
    required this.path,
    this.addedAt,
    this.setupId,
    this.groupId,
    this.harnessVersion,
    this.runDevice,
    this.runOptions,
  });

  TrackedProjectEntity withParent({String? setupId, String? groupId}) {
    return TrackedProjectEntity(
      name: name,
      path: path,
      addedAt: addedAt,
      setupId: setupId,
      groupId: groupId,
      runDevice: runDevice,
      runOptions: runOptions,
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
      runOptions: runOptions,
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
      runOptions: runOptions,
    );
  }

  TrackedProjectEntity withRunOptions(List<RunOptionEntity> runOptions) {
    return TrackedProjectEntity(
      name: name,
      path: path,
      addedAt: addedAt,
      setupId: setupId,
      groupId: groupId,
      harnessVersion: harnessVersion,
      runDevice: runDevice,
      runOptions: runOptions,
    );
  }
}
