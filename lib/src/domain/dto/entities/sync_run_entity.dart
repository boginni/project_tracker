import '../enums/sync_mode_enum.dart';
import 'sync_target_entity.dart';

class SyncRunEntity {
  final String id;
  final SyncModeEnum mode;
  final DateTime? createdAt;
  final String? version;
  final List<SyncTargetEntity> targets;

  const SyncRunEntity({
    required this.id,
    required this.mode,
    required this.targets,
    this.createdAt,
    this.version,
  });

  List<String> get projects => [
    for (final target in targets) ...target.projects,
  ];
}
