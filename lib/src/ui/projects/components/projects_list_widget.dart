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
    required this.currentGroup,
    required this.collapsedSections,
    required this.onToggleSection,
    required this.selection,
    required this.lockedNames,
    required this.onTap,
    required this.onToggleSelected,
    required this.onToggleGroup,
    required this.onOpenGroup,
  });

  final List<ProjectOverviewEntity> projects;
  final bool showsOnlyOpenSessions;
  final String? currentProject;
  final String? currentGroup;
  final Set<String> collapsedSections;
  final ValueSetter<String> onToggleSection;
  final Set<String> selection;
  final Set<String> lockedNames;
  final ValueSetter<ProjectOverviewEntity> onTap;
  final ValueSetter<String> onToggleSelected;
  final ValueSetter<List<String>> onToggleGroup;
  final ValueSetter<String> onOpenGroup;

  @override
  Widget build(BuildContext context) {
    final sections = <String, List<ProjectOverviewEntity>>{};
    final groupIdBySection = <String, String>{};

    for (final overview in projects) {
      if (showsOnlyOpenSessions && overview.liveAgents == 0) {
        continue;
      }

      final sectionTitle =
          overview.lineage.group?.name ??
          overview.lineage.setup?.name ??
          context.l10n.other_projects;

      (sections[sectionTitle] ??= []).add(overview);

      if (overview.lineage.group case final group?) {
        groupIdBySection[sectionTitle] = group.id;
      }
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
            isExpanded: collapsedSections.contains(section.key) == false,
            isCurrent:
                currentGroup != null &&
                groupIdBySection[section.key] == currentGroup,
            onToggle: onToggleGroup,
            onToggleExpanded: () => onToggleSection(section.key),
            onOpen: switch (groupIdBySection[section.key]) {
              final groupId? => () => onOpenGroup(groupId),
              null => null,
            },
          ),

          if (collapsedSections.contains(section.key) == false)
            for (final overview in section.value)
              Padding(
                key: ValueKey(overview.project.name),
                padding: const EdgeInsets.only(left: 24),
                child: ProjectOverviewTile(
                  overview: overview,
                  isCurrent: overview.project.name == currentProject,
                  isSelected: selection.contains(overview.project.name),
                  isLocked: lockedNames.contains(overview.project.name),
                  onTap: () => onTap(overview),
                  onToggleSelected: () =>
                      onToggleSelected(overview.project.name),
                ),
              ),
        ],
      ],
    );
  }
}
