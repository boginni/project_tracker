import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tracked_project_entity.dart';

class ProjectChipsWidget extends StatelessWidget {
  const ProjectChipsWidget({
    super.key,
    required this.projects,
    required this.onTap,
  });

  final List<TrackedProjectEntity> projects;
  final ValueSetter<TrackedProjectEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final project in projects)
          ActionChip(
            avatar: const Icon(Icons.folder_outlined, size: 18),
            label: Text(project.name),
            onPressed: () => onTap(project),
          ),
      ],
    );
  }
}
