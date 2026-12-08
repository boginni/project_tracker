import 'project_harness_entity.dart';
import 'project_lineage_entity.dart';
import 'rule_report_entity.dart';
import 'tracked_project_entity.dart';
import 'working_tree_entity.dart';

class ProjectOverviewEntity {
  final TrackedProjectEntity project;
  final ProjectHarnessEntity harness;
  final List<RuleReportEntity> reports;
  final int pendingRules;
  final ProjectLineageEntity lineage;
  final WorkingTreeEntity? workingTree;
  final int liveAgents;
  final bool isFlutterProject;

  const ProjectOverviewEntity({
    required this.project,
    required this.harness,
    required this.reports,
    required this.pendingRules,
    this.lineage = ProjectLineageEntity.none,
    this.workingTree,
    this.liveAgents = 0,
    this.isFlutterProject = false,
  });

  int get refactorsNeeded => reports
      .where(
        (report) => report.refactor != null,
      )
      .length;
}
