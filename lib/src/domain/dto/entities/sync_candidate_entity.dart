import '../enums/sync_mode_enum.dart';
import 'tracked_project_entity.dart';

class SyncCandidateEntity {
  final TrackedProjectEntity project;
  final String? groupId;
  final int sourceLines;

  const SyncCandidateEntity({
    required this.project,
    required this.sourceLines,
    this.groupId,
  });

  static const _linesPerMinute = 2500;

  static int estimateMinutes(int sourceLines, SyncModeEnum mode) {
    final reading = 4 + sourceLines ~/ _linesPerMinute;

    return switch (mode) {
      SyncModeEnum.audit => reading,
      SyncModeEnum.refactor => reading * 2 + 4,
    };
  }
}
