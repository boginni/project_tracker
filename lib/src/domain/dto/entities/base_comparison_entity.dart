import 'harness_file_diff_entity.dart';

class BaseComparisonEntity {
  final String baseName;
  final String baseDirectory;
  final List<HarnessFileDiffEntity> differences;

  const BaseComparisonEntity({
    required this.baseName,
    required this.baseDirectory,
    this.differences = const [],
  });

  bool get isSameAsBase => differences.isEmpty;
}
