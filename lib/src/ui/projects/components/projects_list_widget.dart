import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import 'project_overview_tile.dart';
import 'projects_group_header_widget.dart';

class ProjectsListWidget extends StatelessWidget {
  const ProjectsListWidget({
    super.key,
    required this.projects,
    required this.showsOnlyOpenSessions,
    required this.currentProject,
    required this.selection,
    required this.lockedNames,
    required this.onTap,
    required this.onToggleSelected,
    required this.onToggleGroup,
  });

  final List<ProjectOverviewEntity> projects;
  final bool showsOnlyOpenSessions;
  final String? currentProject;
  final Set<String> selection;
  final Set<String> lockedNames;
  final ValueSetter<ProjectOverviewEntity> onTap;
  final ValueSetter<String> onToggleSelected;
  final ValueSetter<List<String>> onToggleGroup;

  @override
  Widget build(BuildContext context) {
    final sections = <String, List<ProjectOverviewEntity>>{};

    for (final overview in projects) {
      if (showsOnlyOpenSessions && overview.liveAgents == 0) {
        continue;
      }

      final sectionTitle =
          overview.lineage.group?.name ??
          overview.lineage.setup?.name ??
          context.l10n.other_projects;

      (sections[sectionTitle] ??= []).add(overview);
    }

    if (sections.isEmpty) {
      return Center(child: Text(context.l10n.no_project_has_an_open_session));
    }

    return ListView(
      padding: EdgeInsets.only(bottom: selection.isEmpty ? 16 : 88),
      children: [
        for (final section in sections.entries) ...[
          ProjectsGroupHeaderWidget(
            title: section.key,
            names: [
              for (final member in section.value.where(
                (member) => lockedNames.contains(member.project.name) == false,
              ))
                member.project.name,
            ],
            selection: selection,
            onToggle: onToggleGroup,
          ),

          for (final overview in section.value)
            ProjectOverviewTile(
              key: ValueKey(overview.project.name),
              overview: overview,
              isCurrent: overview.project.name == currentProject,
              isSelected: selection.contains(overview.project.name),
              isLocked: lockedNames.contains(overview.project.name),
              onTap: () => onTap(overview),
              onToggleSelected: () => onToggleSelected(overview.project.name),
            ),
        ],
      ],
    );
  }
}
