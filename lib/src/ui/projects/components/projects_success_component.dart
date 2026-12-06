import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import 'project_overview_tile.dart';

class ProjectsSuccessComponent extends StatelessWidget {
  const ProjectsSuccessComponent({
    super.key,
    required this.projects,
    required this.onTap,
  });

  final List<ProjectOverviewEntity> projects;
  final ValueSetter<ProjectOverviewEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: projects.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final overview = projects[index];

        return ProjectOverviewTile(
          overview: overview,
          onTap: () => onTap(overview),
        );
      },
    );
  }
}
