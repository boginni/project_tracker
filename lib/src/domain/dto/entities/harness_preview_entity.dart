import 'package:feature_git/feature_git.dart';

import '../enums/preview_status_enum.dart';

class HarnessPreviewEntity {
  final PreviewStatusEnum status;
  final String summary;
  final String directory;
  final List<FileDiffEntity> changes;
  final DateTime? updatedAt;

  const HarnessPreviewEntity({
    required this.status,
    required this.directory,
    this.summary = '',
    this.changes = const [],
    this.updatedAt,
  });
}
