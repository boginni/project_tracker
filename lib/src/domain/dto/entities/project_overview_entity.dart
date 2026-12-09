import 'dart:typed_data';

import 'project_harness_entity.dart';
import 'project_lineage_entity.dart';
import 'tracked_project_entity.dart';
import 'working_tree_entity.dart';

class ProjectOverviewEntity {
  final TrackedProjectEntity project;
  final ProjectHarnessEntity harness;
  final ProjectLineageEntity lineage;
  final WorkingTreeEntity? workingTree;
  final int liveAgents;
  final bool isFlutterProject;
  final Uint8List? icon;

  const ProjectOverviewEntity({
    required this.project,
    required this.harness,
    this.lineage = ProjectLineageEntity.none,
    this.workingTree,
    this.liveAgents = 0,
    this.isFlutterProject = false,
    this.icon,
  });
}
