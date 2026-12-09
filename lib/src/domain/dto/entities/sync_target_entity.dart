import '../enums/sync_target_kind_enum.dart';

class SyncTargetEntity {
  final SyncTargetKindEnum kind;
  final String id;
  final List<String> projects;

  const SyncTargetEntity({
    required this.kind,
    required this.id,
    required this.projects,
  });
}
