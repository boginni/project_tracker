import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/clone_progress_entity.dart';
import '../../../domain/dto/entities/project_overview_entity.dart';
import 'projects_clone_banner_widget.dart';
import 'projects_list_widget.dart';
import 'projects_selection_bar_widget.dart';

class ProjectsSuccessComponent extends StatelessWidget {
  const ProjectsSuccessComponent({
    super.key,
    required this.header,
    required this.projects,
    required this.showsOnlyOpenSessions,
    required this.currentProject,
    required this.currentGroup,
    required this.currentDetailKey,
    required this.currentDetail,
    required this.collapsedSections,
    required this.onToggleSection,
    required this.selection,
    required this.isBusy,
    required this.gitResults,
    required this.cloneProgress,
    required this.cloneFailure,
    required this.gitTexts,
    required this.onTap,
    required this.onToggleSelected,
    required this.onToggleGroup,
    required this.onOpenGroup,
    required this.onClearSelection,
    required this.onFetch,
    required this.onClone,
    required this.onReviewCommits,
    required this.onCommitWithOneMessage,
    required this.onCommitWithClaude,
    required this.onPush,
    required this.onSecrets,
    required this.onCommitAndPush,
    required this.onRun,
    required this.onOpenInAgents,
    required this.onBroadcast,
    required this.lockedNames,
    required this.onDismissResults,
    required this.onSignIn,
    required this.onDismissClone,
  });

  final Widget header;
  final List<ProjectOverviewEntity> projects;
  final bool showsOnlyOpenSessions;
  final String? currentProject;
  final String? currentGroup;
  final String? currentDetailKey;
  final AppRoute? currentDetail;
  final Set<String> collapsedSections;
  final ValueSetter<String> onToggleSection;
  final Set<String> selection;
  final bool isBusy;
  final List<GitActionResultEntity> gitResults;
  final CloneProgressEntity? cloneProgress;
  final Failure? cloneFailure;
  final GitTextsEntity gitTexts;
  final ValueSetter<ProjectOverviewEntity> onTap;
  final ValueSetter<String> onToggleSelected;
  final ValueSetter<List<String>> onToggleGroup;
  final ValueSetter<String> onOpenGroup;
  final VoidCallback onClearSelection;
  final VoidCallback onFetch;
  final VoidCallback onClone;
  final VoidCallback onReviewCommits;
  final VoidCallback onCommitWithOneMessage;
  final VoidCallback onCommitWithClaude;
  final VoidCallback onPush;
  final VoidCallback onSecrets;
  final VoidCallback onCommitAndPush;
  final VoidCallback onRun;
  final VoidCallback onOpenInAgents;
  final VoidCallback onBroadcast;
  final Set<String> lockedNames;
  final VoidCallback onDismissResults;
  final VoidCallback onSignIn;
  final VoidCallback onDismissClone;

  static const listWidth = 360.0;

  @override
  Widget build(BuildContext context) {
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
              if (cloneProgress != null || cloneFailure != null)
                ProjectsCloneBannerWidget(
                  progress: cloneProgress,
                  failure: cloneFailure,
                  onSignIn: onSignIn,
                  onDismiss: onDismissClone,
                ),
              if (gitResults.isNotEmpty)
                GitResultsBannerWidget(
                  results: gitResults,
                  texts: gitTexts,
                  onDismiss: onDismissResults,
                ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ProjectsListWidget(
                        projects: projects,
                        showsOnlyOpenSessions: showsOnlyOpenSessions,
                        currentProject: currentProject,
                        currentGroup: currentGroup,
                        collapsedSections: collapsedSections,
                        onToggleSection: onToggleSection,
                        selection: selection,
                        lockedNames: lockedNames,
                        onTap: onTap,
                        onToggleSelected: onToggleSelected,
                        onToggleGroup: onToggleGroup,
                        onOpenGroup: onOpenGroup,
                      ),
                    ),
                    if (selection.isNotEmpty)
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: Material(
                          elevation: 6,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: ProjectsSelectionBarWidget(
                            count: selection.length,
                            isBusy: isBusy,
                            texts: gitTexts,
                            onClear: onClearSelection,
                            onFetch: onFetch,
                            onClone: onClone,
                            onReviewCommits: onReviewCommits,
                            onCommitWithOneMessage: onCommitWithOneMessage,
                            onCommitWithClaude: onCommitWithClaude,
                            onPush: onPush,
                            onSecrets: onSecrets,
                            onCommitAndPush: onCommitAndPush,
                            onOpenInAgents: onOpenInAgents,
                            onRun: onRun,
                            onBroadcast: onBroadcast,
                          ),
                        ),
                      ),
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
                  key: ValueKey(currentDetailKey),
                  child: detail.toScreen(),
                ),
        ),
      ],
    );
  }
}
