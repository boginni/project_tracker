import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_action_result_entity.dart';
import '../../../domain/dto/entities/project_overview_entity.dart';
import '../controllers/commit_mode_enum.dart';
import 'git_results_banner_widget.dart';
import 'project_bulk_actions_component.dart';
import 'project_overview_tile.dart';

class ProjectsSuccessComponent extends StatelessWidget {
  const ProjectsSuccessComponent({
    super.key,
    required this.header,
    required this.projects,
    required this.currentProject,
    required this.currentDetail,
    required this.selection,
    required this.isBusy,
    required this.gitResults,
    required this.onTap,
    required this.onToggleSelected,
    required this.onToggleGroup,
    required this.onClearSelection,
    required this.onFetch,
    required this.onCommit,
    required this.onRun,
    required this.onDismissResults,
  });

  final Widget header;
  final List<ProjectOverviewEntity> projects;
  final String? currentProject;
  final AppRoute? currentDetail;
  final Set<String> selection;
  final bool isBusy;
  final List<GitActionResultEntity> gitResults;
  final ValueSetter<ProjectOverviewEntity> onTap;
  final ValueSetter<String> onToggleSelected;
  final ValueSetter<List<String>> onToggleGroup;
  final VoidCallback onClearSelection;
  final VoidCallback onFetch;
  final ValueSetter<CommitModeEnum> onCommit;
  final VoidCallback onRun;
  final VoidCallback onDismissResults;

  static const listWidth = 360.0;

  @override
  Widget build(BuildContext context) {
    final sections = <String, List<ProjectOverviewEntity>>{};

    for (final overview in projects) {
      final key =
          overview.lineage.group?.name ??
          overview.lineage.setup?.name ??
          context.l10n.other_projects;
      (sections[key] ??= []).add(overview);
    }

    final detail = currentDetail;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: listWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              if (selection.isNotEmpty)
                ProjectBulkActionsComponent(
                  count: selection.length,
                  isBusy: isBusy,
                  onFetch: onFetch,
                  onCommit: onCommit,
                  onRun: onRun,
                  onClear: onClearSelection,
                ),
              if (gitResults.isNotEmpty)
                GitResultsBannerWidget(
                  results: gitResults,
                  onDismiss: onDismissResults,
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final MapEntry(key: title, value: members)
                        in sections.entries) ...[
                      _SectionHeader(
                        title: title,
                        names: [for (final m in members) m.project.name],
                        selection: selection,
                        onToggle: onToggleGroup,
                      ),
                      for (final overview in members)
                        ProjectOverviewTile(
                          key: ValueKey(overview.project.name),
                          overview: overview,
                          isCurrent: overview.project.name == currentProject,
                          isSelected: selection.contains(
                            overview.project.name,
                          ),
                          onTap: () => onTap(overview),
                          onToggleSelected: () =>
                              onToggleSelected(overview.project.name),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: detail == null
              ? Center(child: Text(context.l10n.select_a_project))
              : KeyedSubtree(
                  key: ValueKey(currentProject),
                  child: detail.toScreen(),
                ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.names,
    required this.selection,
    required this.onToggle,
  });

  final String title;
  final List<String> names;
  final Set<String> selection;
  final ValueSetter<List<String>> onToggle;

  @override
  Widget build(BuildContext context) {
    final selected = names.where(selection.contains).length;

    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 12),
      child: Row(
        children: [
          Checkbox(
            tristate: true,
            value: selected == 0
                ? false
                : selected == names.length
                ? true
                : null,
            onChanged: (_) => onToggle(names),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
