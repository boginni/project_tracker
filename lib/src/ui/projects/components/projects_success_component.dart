import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import 'project_overview_tile.dart';
import 'projects_group_header_widget.dart';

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
    required this.gitTexts,
    required this.onTap,
    required this.onToggleSelected,
    required this.onToggleGroup,
    required this.onClearSelection,
    required this.onFetch,
    required this.onReviewCommits,
    required this.onCommitWithOneMessage,
    required this.onCommitWithClaude,
    required this.onPush,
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
  final GitTextsEntity gitTexts;
  final ValueSetter<ProjectOverviewEntity> onTap;
  final ValueSetter<String> onToggleSelected;
  final ValueSetter<List<String>> onToggleGroup;
  final VoidCallback onClearSelection;
  final VoidCallback onFetch;
  final VoidCallback onReviewCommits;
  final VoidCallback onCommitWithOneMessage;
  final VoidCallback onCommitWithClaude;
  final VoidCallback onPush;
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
                GitBulkActionsBar(
                  count: selection.length,
                  isBusy: isBusy,
                  texts: gitTexts,
                  onClear: onClearSelection,
                  onFetch: onFetch,
                  onReviewCommits: onReviewCommits,
                  onCommitWithOneMessage: onCommitWithOneMessage,
                  onPush: onPush,
                  extraCommitOptions: [
                    CommitOptionEntity(
                      icon: Icons.auto_awesome,
                      title: context.l10n.claude_commits_each,
                      description:
                          context.l10n.one_agent_per_project_writes_messages,
                      onSelected: onCommitWithClaude,
                    ),
                  ],
                  trailing: [
                    IconButton(
                      tooltip: context.l10n.run,
                      onPressed: onRun,
                      icon: const Icon(Icons.play_arrow),
                    ),
                  ],
                ),
              if (gitResults.isNotEmpty)
                GitResultsBannerWidget(
                  results: gitResults,
                  texts: gitTexts,
                  onDismiss: onDismissResults,
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final MapEntry(key: title, value: members)
                        in sections.entries) ...[
                      ProjectsGroupHeaderWidget(
                        title: title,
                        names: [
                          for (final member in members) member.project.name,
                        ],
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
