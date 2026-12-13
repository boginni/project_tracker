import '../enums/sync_target_kind_enum.dart';

class SyncTargetEntity {
  final SyncTargetKindEnum kind;
  final String id;
  final List<String> projects;
  final String? sessionId;

  const SyncTargetEntity({
    required this.kind,
    required this.id,
    required this.projects,
    this.sessionId,
  });
}
