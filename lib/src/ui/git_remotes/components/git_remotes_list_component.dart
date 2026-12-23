import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_remote_entity.dart';
import '../controllers/git_remotes_store.dart';
import 'git_remote_tile.dart';

/// The remotes for [state], one tile each.
class GitRemotesListComponent extends StatelessWidget {
  const GitRemotesListComponent({
    super.key,
    required this.state,
    required this.editingName,
    required this.isEnabled,
    required this.onEdit,
    required this.onRemove,
  });

  final GitRemotesStoreState state;
  final String? editingName;
  final bool isEnabled;
  final ValueSetter<GitRemoteEntity> onEdit;
  final ValueSetter<GitRemoteEntity> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = this.state;

    return switch (state) {
      GitRemotesStoreInitialState() => const SizedBox(height: 48),
      GitRemotesStoreLoadingState() => const SizedBox(
        height: 48,
        child: Center(child: CircularProgressIndicator()),
      ),
      GitRemotesStoreEmptyState() => ListTile(
        leading: Icon(
          Icons.cloud_off_outlined,
          color: Theme.of(context).colorScheme.error,
        ),
        title: Text(l10n.no_remote_it_cant_be_cloned_on_another_machine),
      ),
      GitRemotesStoreFailureState() => ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(l10n.could_not_read_the_remotes),
      ),
      GitRemotesStoreSuccessState(:final remotes) => ListView.builder(
        shrinkWrap: true,
        itemCount: remotes.length,
        itemBuilder: (context, index) {
          final remote = remotes[index];

          return GitRemoteTile(
            remote: remote,
            isEditing: remote.name == editingName,
            isEnabled: isEnabled,
            onEdit: () => onEdit(remote),
            onRemove: () => onRemove(remote),
          );
        },
      ),
    };
  }
}
