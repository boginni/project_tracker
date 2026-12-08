import '../enums/preview_status_enum.dart';
import 'harness_file_diff_entity.dart';

class HarnessPreviewEntity {
  final PreviewStatusEnum status;
  final String summary;
  final String directory;
  final List<HarnessFileDiffEntity> changes;
  final DateTime? updatedAt;

  const HarnessPreviewEntity({
    required this.status,
    required this.directory,
    this.summary = '',
    this.changes = const [],
    this.updatedAt,
  });
}
