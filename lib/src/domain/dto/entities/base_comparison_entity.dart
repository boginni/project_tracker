import 'package:feature_git/feature_git.dart';

class BaseComparisonEntity {
  final String baseName;
  final String baseDirectory;
  final List<FileDiffEntity> differences;

  const BaseComparisonEntity({
    required this.baseName,
    required this.baseDirectory,
    this.differences = const [],
  });

  bool get isSameAsBase => differences.isEmpty;
}
