import '../../../domain/dto/entities/tracked_project_entity.dart';

class TrackedProjectModel extends TrackedProjectEntity {
  const TrackedProjectModel({
    required super.name,
    required super.path,
    super.addedAt,
    super.setupId,
    super.groupId,
    super.harnessSyncedAt,
  });

  factory TrackedProjectModel.fromJson(Map<String, dynamic> json) {
    return TrackedProjectModel(
      name: json['name'] as String? ?? '',
      path: json['path'] as String? ?? '',
      addedAt: DateTime.tryParse(json['addedAt'] as String? ?? ''),
      setupId: json['setup'] as String?,
      groupId: json['group'] as String?,
      harnessSyncedAt: DateTime.tryParse(
        json['harnessSyncedAt'] as String? ?? '',
      ),
    );
  }

  factory TrackedProjectModel.fromEntity(TrackedProjectEntity entity) {
    return TrackedProjectModel(
      name: entity.name,
      path: entity.path,
      addedAt: entity.addedAt,
      setupId: entity.setupId,
      groupId: entity.groupId,
      harnessSyncedAt: entity.harnessSyncedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      if (addedAt case final addedAt?) 'addedAt': addedAt.toIso8601String(),
      'setup': ?setupId,
      'group': ?groupId,
      if (harnessSyncedAt case final syncedAt?)
        'harnessSyncedAt': syncedAt.toIso8601String(),
    };
  }
}
