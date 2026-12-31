import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/clone_progress_entity.dart';
import '../../../domain/failures/tracker_failures.dart';

class ProjectsCloneBannerWidget extends StatelessWidget {
  const ProjectsCloneBannerWidget({
    super.key,
    required this.progress,
    required this.failure,
    required this.onSignIn,
    required this.onDismiss,
  });

  final CloneProgressEntity? progress;
  final Failure? failure;
  final VoidCallback onSignIn;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final failure = this.failure;
    final progress = this.progress;
    final total = progress?.total;
    final currentProjectName = progress?.currentProjectName;
    final doneCount = progress?.results.length ?? 0;
    final hasNothingToClone = progress?.hasNothingToClone ?? false;
    final isRunning = failure == null && hasNothingToClone == false;

    final progressMessage = switch (currentProjectName) {
      final name? => l10n.cloning_x_y_of_z(name, doneCount + 1, total ?? 0),
      null => l10n.looking_for_the_missing_projects,
    };

    final message = switch (failure) {
      SignedOutFailure() => l10n.sign_in_to_clone_your_projects,
      AccountNotConfiguredFailure() => l10n.no_firebase_project_set_up_message,
      AccountPermissionDeniedFailure() =>
        l10n.firestore_refused_access_publish_the_rules_message,
      Failure() => l10n.could_not_clone_the_projects,
      null =>
        hasNothingToClone
            ? l10n.the_selected_projects_are_already_on_this_computer
            : progressMessage,
    };

    return Material(
      color: failure == null
          ? colorScheme.primaryContainer
          : colorScheme.errorContainer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                Expanded(child: Text(message)),
                if (failure is SignedOutFailure)
                  TextButton(onPressed: onSignIn, child: Text(l10n.sign_in)),
                if (isRunning == false)
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          if (isRunning)
            LinearProgressIndicator(
              value: total == null || doneCount == 0 ? null : doneCount / total,
            ),
        ],
      ),
    );
  }
}
