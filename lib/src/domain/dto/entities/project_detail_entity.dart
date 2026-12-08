import 'base_comparison_entity.dart';
import 'harness_preview_entity.dart';
import 'harness_tree_entity.dart';
import 'project_harness_entity.dart';
import 'project_lineage_entity.dart';
import 'project_rule_status_entity.dart';
import 'tracked_project_entity.dart';

class ProjectDetailEntity {
  final TrackedProjectEntity project;
  final ProjectHarnessEntity harness;
  final List<ProjectRuleStatusEntity> rules;
  final ProjectLineageEntity lineage;
  final HarnessTreeEntity tree;
  final BaseComparisonEntity? baseComparison;
  final HarnessPreviewEntity? preview;

  const ProjectDetailEntity({
    required this.project,
    required this.harness,
    required this.rules,
    required this.lineage,
    required this.tree,
    this.baseComparison,
    this.preview,
  });
}
