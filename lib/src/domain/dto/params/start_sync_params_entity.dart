import '../entities/sync_target_entity.dart';
import '../enums/sync_mode_enum.dart';

class StartSyncParamsEntity {
  final SyncModeEnum mode;
  final List<SyncTargetEntity> targets;

  const StartSyncParamsEntity({
    required this.mode,
    required this.targets,
  });
}
