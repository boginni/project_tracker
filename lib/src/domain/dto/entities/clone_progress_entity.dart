import 'package:feature_git/feature_git.dart';

class CloneProgressEntity {
  const CloneProgressEntity({
    this.total,
    this.currentProjectName,
    this.results = const [],
  });

  /// How many projects are missing; null while that is still being found out.
  final int? total;

  /// Null before the first clone and after the last one.
  final String? currentProjectName;
  final List<GitActionResultEntity> results;

  bool get hasNothingToClone => total == 0;
}
