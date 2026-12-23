import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_remote_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../controllers/git_remotes_store.dart';
import 'git_remote_form_widget.dart';
import 'git_remotes_list_component.dart';

class GitRemotesDialog extends StatelessWidget {
  const GitRemotesDialog({
    super.key,
    required this.store,
    required this.onEdit,
    required this.onRemove,
    required this.onSubmit,
    required this.onCancelEditing,
  });

  final GitRemotesStore store;
  final ValueSetter<GitRemoteEntity> onEdit;
  final ValueSetter<GitRemoteEntity> onRemove;
  final VoidCallback onSubmit;
  final VoidCallback onCancelEditing;

  Future<void> confirmRemoving(
    BuildContext context,
    GitRemoteEntity remote,
  ) async {
    final l10n = context.l10n;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.remove_the_remote_x(remote.name)),
          content: Text(remote.url),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.remove),
            ),
          ],
        );
      },
    );

    if (isConfirmed ?? false) {
      onRemove(remote);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final failure = store.failure;
        final failureText = switch (failure) {
          GitCommandFailure(:final output) => output,
          null => null,
          _ => l10n.unknown_error,
        };

        return AlertDialog(
          title: Text(l10n.git_remotes_of_x(store.projectName)),
          content: SizedBox(
            width: 640,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: GitRemotesListComponent(
                    state: store.state,
                    editingName: store.editingName,
                    isEnabled: store.isSubmitting == false,
                    onEdit: onEdit,
                    onRemove: (remote) => confirmRemoving(context, remote),
                  ),
                ),
                const Divider(height: 24),
                GitRemoteFormWidget(
                  store: store,
                  onSubmit: onSubmit,
                  onCancelEditing: onCancelEditing,
                ),
                if (failureText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      failureText,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }
}
