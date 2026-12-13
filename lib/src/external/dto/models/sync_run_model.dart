import '../../../domain/dto/entities/sync_run_entity.dart';
import '../../../domain/dto/entities/sync_target_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import '../../../domain/dto/enums/sync_target_kind_enum.dart';

class SyncRunModel extends SyncRunEntity {
  const SyncRunModel({
    required super.id,
    required super.mode,
    required super.targets,
    super.createdAt,
    super.version,
  });

  factory SyncRunModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
  }) {
    final targets = json['targets'];

    return SyncRunModel(
      id: json['id'] as String? ?? fallbackId,
      mode: json['mode'] == 'refactor'
          ? SyncModeEnum.refactor
          : SyncModeEnum.audit,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      version: json['version'] as String?,
      targets: [
        if (targets is List)
          for (final target in targets.whereType<Map<String, dynamic>>())
            SyncTargetEntity(
              kind: target['kind'] == 'group'
                  ? SyncTargetKindEnum.group
                  : SyncTargetKindEnum.project,
              id: target['id'] as String? ?? '',
              projects: [
                if (target['projects'] case final List<dynamic> projects)
                  ...projects.whereType<String>(),
              ],
              sessionId: target['sessionId'] as String?,
            ),
      ],
    );
  }

  static Map<String, dynamic> toJson(SyncRunEntity sync) {
    return {
      'id': sync.id,
      'mode': sync.mode.name,
      'createdAt': sync.createdAt?.toIso8601String(),
      'version': sync.version,
      'targets': [
        for (final target in sync.targets)
          {
            'kind': target.kind.name,
            'id': target.id,
            'projects': target.projects,
            'sessionId': ?target.sessionId,
          },
      ],
    };
  }
}
