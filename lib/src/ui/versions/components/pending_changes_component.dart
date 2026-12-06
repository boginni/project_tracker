import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../controllers/commit_store.dart';
import 'file_diff_tile.dart';

class PendingChangesComponent extends StatelessWidget {
  const PendingChangesComponent({
    super.key,
    required this.changes,
    required this.expandedPaths,
    required this.commitStore,
    required this.onToggleFile,
    required this.onCommit,
  });

  final List<HarnessFileDiffEntity> changes;
  final Set<String> expandedPaths;
  final CommitStore commitStore;
  final ValueSetter<String> onToggleFile;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              '${context.l10n.pending_changes} (${changes.length})',
              style: textTheme.titleMedium,
            ),
            if (changes.isEmpty) ...[
              Text(context.l10n.no_pending_changes),
              Text(
                context.l10n.harness_changes_wait_here_until_committed,
                style: textTheme.bodySmall,
              ),
            ] else ...[
              for (final diff in changes)
                FileDiffTile(
                  diff: diff,
                  isExpanded: expandedPaths.contains(diff.path),
                  onToggle: () => onToggleFile(diff.path),
                ),
              ValueListenableBuilder(
                valueListenable: commitStore,
                builder: (context, state, child) {
                  final isCommitting = state is CommitStoreCommittingState;

                  return Form(
                    key: commitStore.formKey,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: commitStore.messageController,
                            enabled: !isCommitting,
                            onFieldSubmitted: (_) => onCommit(),
                            validator: (value) =>
                                (value?.trim().isEmpty ?? true)
                                ? context.l10n.message_cannot_be_empty
                                : null,
                            decoration: InputDecoration(
                              labelText: context.l10n.version_message,
                              errorText: switch (state) {
                                CommitStoreFailureState(:final failure) =>
                                  failure.toString(),
                                _ => null,
                              },
                            ),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: isCommitting ? null : onCommit,
                          icon: const Icon(Icons.commit),
                          label: Text(context.l10n.commit),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
