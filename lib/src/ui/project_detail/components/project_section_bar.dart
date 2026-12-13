import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../controllers/project_section_enum.dart';

class ProjectSectionBar extends StatelessWidget {
  const ProjectSectionBar({
    super.key,
    required this.section,
    required this.onSelected,
  });

  final ProjectSectionEnum section;
  final ValueSetter<ProjectSectionEnum> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SegmentedButton<ProjectSectionEnum>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: ProjectSectionEnum.overview,
            icon: const Icon(Icons.dashboard_outlined),
            label: Text(context.l10n.overview),
          ),
          ButtonSegment(
            value: ProjectSectionEnum.harness,
            icon: const Icon(Icons.rule),
            label: Text(context.l10n.harness),
          ),
        ],
        selected: {section},
        onSelectionChanged: (selected) => onSelected(selected.single),
      ),
    );
  }
}
