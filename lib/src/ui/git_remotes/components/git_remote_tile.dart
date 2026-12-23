import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_remote_entity.dart';

class GitRemoteTile extends StatelessWidget {
  const GitRemoteTile({
    super.key,
    required this.remote,
    required this.isEditing,
    required this.isEnabled,
    required this.onEdit,
    required this.onRemove,
  });

  final GitRemoteEntity remote;
  final bool isEditing;
  final bool isEnabled;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListTile(
      dense: true,
      selected: isEditing,
      leading: const Icon(Icons.cloud_outlined),
      title: Text(remote.name),
      subtitle: SelectableText(remote.url, maxLines: 1),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.edit_remote,
            onPressed: isEnabled ? onEdit : null,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.remove,
            onPressed: isEnabled ? onRemove : null,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
