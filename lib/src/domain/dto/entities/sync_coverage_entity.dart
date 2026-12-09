import '../enums/sync_coverage_result_enum.dart';

class SyncCoverageEntity {
  final String section;
  final SyncCoverageResultEnum result;
  final String note;

  const SyncCoverageEntity({
    required this.section,
    required this.result,
    this.note = '',
  });
}
