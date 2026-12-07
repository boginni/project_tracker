import 'refactor_need_entity.dart';

class RuleRefactorTargetEntity {
  final String name;
  final String directory;
  final String reportFilePath;
  final RefactorNeedEntity refactor;

  const RuleRefactorTargetEntity({
    required this.name,
    required this.directory,
    required this.reportFilePath,
    required this.refactor,
  });
}
