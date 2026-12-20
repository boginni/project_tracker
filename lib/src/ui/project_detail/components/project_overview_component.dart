import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_detail_entity.dart';
import 'project_header_component.dart';

/// The overview section: the project's header above its activity.
class ProjectOverviewComponent extends StatelessWidget {
  const ProjectOverviewComponent({
    super.key,
    required this.detail,
    required this.activity,
    required this.headerTrailing,
  });

  final ProjectDetailEntity? detail;
  final Widget activity;
  final Widget headerTrailing;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: ProjectHeaderComponent(
              detail: detail,
              trailing: headerTrailing,
            ),
          ),
        Expanded(child: activity),
      ],
    );
  }
}
