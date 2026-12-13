import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/commit_review_store.dart';
import 'commit_review_actions_component.dart';
import 'commit_review_card.dart';

class CommitReviewDialog extends StatelessWidget {
  const CommitReviewDialog({
    super.key,
    required this.store,
    required this.onTogglePath,
    required this.onCommit,
  });

  final CommitReviewStore store;
  final ValueSetter<String> onTogglePath;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;

        return Dialog(
          insetPadding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.review_and_commit,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (state) {
                  CommitReviewStoreInitialState() ||
                  CommitReviewStoreLoadingState() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  CommitReviewStoreFailureState(:final failure) => Center(
                    child: Text(failure.toString()),
                  ),
                  CommitReviewStoreSuccessState(:final changes) => ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      for (final result in store.results)
                        ListTile(
                          dense: true,
                          leading: Icon(
                            result.isSuccess
                                ? Icons.check
                                : Icons.error_outline,
                          ),
                          title: Text(result.projectName),
                          subtitle: SelectableText(result.output),
                        ),
                      for (final project in changes)
                        CommitReviewCard(
                          changes: project,
                          messageController: store.messageControllerOf(
                            project.project.name,
                          ),
                          isEnabled: !store.isCommitting,
                          expandedPaths: store.expandedPaths,
                          onTogglePath: onTogglePath,
                        ),
                    ],
                  ),
                },
              ),
              CommitReviewActionsComponent(
                isCommitting: store.isCommitting,
                onCommit: state is CommitReviewStoreSuccessState
                    ? onCommit
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
