import '../../../../domain/dto/enums/preview_status_enum.dart';

class PreviewStatusRecord {
  const PreviewStatusRecord({
    required this.status,
    this.summary = '',
    this.updatedAt,
  });

  final PreviewStatusEnum status;
  final String summary;
  final DateTime? updatedAt;
}
