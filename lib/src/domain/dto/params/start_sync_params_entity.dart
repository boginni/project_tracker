import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../failures/tracker_failures.dart';
import '../entities/sync_target_entity.dart';
import '../entities/tracked_project_entity.dart';
import '../enums/sync_mode_enum.dart';

class StartSyncParamsEntity {
  final SyncModeEnum mode;
  final List<SyncTargetEntity> targets;

  const StartSyncParamsEntity({
    required this.mode,
    required this.targets,
  });

  /// What keeps the sync from starting, or null when nothing does.
  Failure? failureFor(List<TrackedProjectEntity> projects) {
    final names = [for (final target in targets) ...target.projects];
    final trackedNames = {for (final project in projects) project.name};
    final unknownName = names
        .where((name) => !trackedNames.contains(name))
        .firstOrNull;

    if (names.isEmpty) {
      return EmptySyncFailure(StackTrace.current);
    }

    return unknownName == null
        ? null
        : ProjectNotFoundFailure(unknownName, StackTrace.current);
  }
}
