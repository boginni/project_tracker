import 'dart:typed_data';

import 'package:feature_git/feature_git.dart';

import 'project_harness_entity.dart';
import 'project_lineage_entity.dart';
import 'tracked_project_entity.dart';

class ProjectOverviewEntity {
  final TrackedProjectEntity project;
  final ProjectHarnessEntity harness;
  final ProjectLineageEntity lineage;
  final WorkingTreeEntity? workingTree;

  final String? remoteUrl;
  final int liveAgents;
  final bool isFlutterProject;
  final Uint8List? icon;

  const ProjectOverviewEntity({
    required this.project,
    required this.harness,
    this.lineage = ProjectLineageEntity.none,
    this.workingTree,
    this.remoteUrl,
    this.liveAgents = 0,
    this.isFlutterProject = false,
    this.icon,
  });
}
