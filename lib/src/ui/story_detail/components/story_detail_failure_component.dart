import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';

class StoryDetailFailureComponent extends StatelessWidget {
  const StoryDetailFailureComponent({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(switch (failure) {
            WorkspaceNotFoundFailure() => context.l10n.workspace_not_found,
            StoryNotFoundFailure() => context.l10n.story_not_found,
            _ => failure.toString(),
          }),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(context.l10n.try_again),
          ),
        ],
      ),
    );
  }
}
