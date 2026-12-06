import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_detail_entity.dart';
import '../../../domain/dto/entities/project_rule_status_entity.dart';
import 'harness_files_component.dart';
import 'project_header_component.dart';
import 'project_lineage_component.dart';
import 'project_rules_component.dart';

class ProjectDetailSuccessComponent extends StatelessWidget {
  const ProjectDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.onTapRule,
    required this.onOpenFile,
    required this.onSetParent,
  });

  final ProjectDetailEntity detail;
  final ValueSetter<ProjectRuleStatusEntity> onTapRule;
  final ValueSetter<String> onOpenFile;
  final void Function({String? setupId, String? groupId}) onSetParent;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProjectHeaderComponent(detail: detail),
        const SizedBox(height: 16),
        ProjectLineageComponent(
          lineage: detail.lineage,
          tree: detail.tree,
          onOpenFile: onOpenFile,
          onSetParent: onSetParent,
        ),
        const SizedBox(height: 24),
        ProjectRulesComponent(rules: detail.rules, onTap: onTapRule),
        const SizedBox(height: 24),
        HarnessFilesComponent(
          files: detail.harness.files,
          onOpen: (file) => onOpenFile(
            '${detail.project.path}/${file.relativePath}',
          ),
        ),
      ],
    );
  }
}
