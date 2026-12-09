import 'alignment_result_entity.dart';

class AlignmentEntryEntity {
  final String principleId;
  final String title;
  final String resultFilePath;
  final AlignmentResultEntity? result;

  const AlignmentEntryEntity({
    required this.principleId,
    required this.title,
    required this.resultFilePath,
    this.result,
  });
}
