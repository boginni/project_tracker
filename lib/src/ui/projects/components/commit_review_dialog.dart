import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';
import '../controllers/commit_review_store.dart';
import 'change_diff_tile.dart';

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
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 8,
                              children: [
                                Text(
                                  [
                                    project.project.name,
                                    ?project.workingTree?.branch,
                                  ].join(' · '),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                if (!project.hasChanges)
                                  Text(context.l10n.nothing_to_commit)
                                else ...[
                                  TextField(
                                    controller: store.messageControllerOf(
                                      project.project.name,
                                    ),
                                    enabled: !store.isCommitting,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.commit_message,
                                      helperText: context
                                          .l10n
                                          .leave_empty_to_skip_this_project,
                                    ),
                                  ),
                                  for (final diff in [
                                    ...project.diffs,
                                    for (final path in project.untrackedPaths)
                                      HarnessFileDiffEntity(
                                        path: path,
                                        kind: FileChangeKindEnum.added,
                                        lines: const [],
                                      ),
                                  ])
                                    ChangeDiffTile(
                                      diff: diff,
                                      isExpanded: store.expandedPaths.contains(
                                        '${project.project.name}/${diff.path}',
                                      ),
                                      onToggle: () => onTogglePath(
                                        '${project.project.name}/${diff.path}',
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                },
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: [
                    if (store.isCommitting)
                      const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    FilledButton(
                      onPressed:
                          store.isCommitting ||
                              state is! CommitReviewStoreSuccessState
                          ? null
                          : onCommit,
                      child: Text(context.l10n.commit_projects_with_a_message),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
