import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';
import 'project_branch_widget.dart';
import 'project_git_state_widget.dart';
import 'project_sync_warnings_widget.dart';

/// The git part of an open project's card for [state].
///
/// The [ProjectBranchWidget] comes last, just above the agents.
class OpenProjectGitSectionWidget extends StatelessWidget {
  const OpenProjectGitSectionWidget({
    super.key,
    required this.state,
    required this.isGroup,
    required this.onOpenRemotes,
  });

  final OpenProjectGitState state;
  final bool isGroup;
  final VoidCallback? onOpenRemotes;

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
        ProjectGitStateWidget(state: state),
        warnings,
        const Divider(height: 8),
        ProjectBranchWidget(state: state),
      ],
    );
  }
}
