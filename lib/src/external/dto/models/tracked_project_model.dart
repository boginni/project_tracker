import 'run_option_model.dart';
import '../../../domain/dto/entities/tracked_project_entity.dart';

class TrackedProjectModel extends TrackedProjectEntity {
  const TrackedProjectModel({
    required super.name,
    required super.path,
    super.addedAt,
    super.setupId,
    super.groupId,
    super.harnessVersion,
    super.runDevice,
    super.runOptions,
  });

  factory TrackedProjectModel.fromJson(Map<String, dynamic> json) {
    return TrackedProjectModel(
      name: json['name'] as String? ?? '',
      path: json['path'] as String? ?? '',
      addedAt: DateTime.tryParse(json['addedAt'] as String? ?? ''),
      setupId: json['setup'] as String?,
      groupId: json['group'] as String?,
      harnessVersion: json['harnessVersion'] as String?,
      runDevice: json['runDevice'] as String?,
      runOptions: switch (json['runOptions']) {
        final List<dynamic> options => [
          for (final option in options.whereType<Map<String, dynamic>>())
            RunOptionModel.fromJson(option),
        ],
        _ => null,
      },
    );
  }

  factory TrackedProjectModel.fromEntity(TrackedProjectEntity entity) {
    return TrackedProjectModel(
      name: entity.name,
      path: entity.path,
      addedAt: entity.addedAt,
      setupId: entity.setupId,
      groupId: entity.groupId,
      harnessVersion: entity.harnessVersion,
      runDevice: entity.runDevice,
      runOptions: entity.runOptions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      if (addedAt case final addedAt?) 'addedAt': addedAt.toIso8601String(),
      'setup': ?setupId,
      'group': ?groupId,
      'harnessVersion': ?harnessVersion,
      'runDevice': ?runDevice,
      if (runOptions case final runOptions?)
        'runOptions': [
          for (final option in runOptions)
            RunOptionModel.fromEntity(option).toJson(),
        ],
    };
  }
}
