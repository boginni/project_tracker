import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class CommitReviewActionsComponent extends StatelessWidget {
  const CommitReviewActionsComponent({
    super.key,
    required this.isCommitting,
    required this.onCommit,
  });

  final bool isCommitting;
  final VoidCallback? onCommit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          if (isCommitting)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          FilledButton(
            onPressed: isCommitting ? null : onCommit,
            child: Text(context.l10n.commit_projects_with_a_message),
          ),
        ],
      ),
    );
  }
}
