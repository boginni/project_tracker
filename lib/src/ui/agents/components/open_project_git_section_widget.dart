import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';
import '../controllers/project_git_action_enum.dart';
import 'project_git_menu_widget.dart';

import 'project_branch_widget.dart';
import 'project_git_state_widget.dart';
import 'project_sync_warnings_widget.dart';

/// The git part of an open project's card for [state].
///
/// The [ProjectBranchWidget] comes last, just above the agents.
class OpenProjectGitSectionWidget extends StatelessWidget {
  const OpenProjectGitSectionWidget({
    super.key,
    required this.card,
    required this.state,
    required this.isGroup,
    required this.onOpenRemotes,
    required this.onGitAction,
  });

  final OpenProjectStore card;
  final OpenProjectGitState state;
  final bool isGroup;
  final VoidCallback? onOpenRemotes;
  final ValueSetter<ProjectGitActionEnum> onGitAction;

  @override
  Widget build(BuildContext context) {
    final warnings = switch (state) {
      OpenProjectGitSuccessState(:final git) => ProjectSyncWarningsWidget(
        git: git,
        isGroup: isGroup,
        onOpenRemotes: onOpenRemotes,
      ),
      _ => const SizedBox(height: ProjectSyncWarningsWidget.height),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ProjectGitStateWidget(
                state: state,
                secretCount: card.secretCount,
              ),
            ),
            ProjectGitMenuWidget(
              card: card,
              onAction: onGitAction,
              onOpenRemotes: onOpenRemotes,
            ),
          ],
        ),
        warnings,
        const Divider(height: 8),
        ProjectBranchWidget(state: state),
      ],
    );
  }
}
