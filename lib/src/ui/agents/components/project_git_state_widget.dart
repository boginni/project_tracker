import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';
import 'project_git_counts_widget.dart';

class ProjectGitStateWidget extends StatelessWidget {
  const ProjectGitStateWidget({
    super.key,
    required this.state,
    required this.secretCount,
  });

  final OpenProjectGitState state;
  final int secretCount;

  static const height = 28.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Align(
        alignment: Alignment.centerLeft,
        child: switch (state) {
          OpenProjectGitInitialState() => const SizedBox.shrink(),
          OpenProjectGitLoadingState() => const SizedBox(
            width: 120,
            child: LinearProgressIndicator(),
          ),
          OpenProjectGitFailureState(:final failure) => Tooltip(
            message: failure.toString(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 18,
                  color: Theme.of(context).colorScheme.error,
                ),
                Text(context.l10n.could_not_read_git),
              ],
            ),
          ),
          OpenProjectGitSuccessState(:final git) => ProjectGitCountsWidget(
            git: git,
            secretCount: secretCount,
          ),
        },
      ),
    );
  }
}
