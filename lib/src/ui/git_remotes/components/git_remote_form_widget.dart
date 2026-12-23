import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/git_remotes_store.dart';

/// The form that adds a remote, or edits [GitRemotesStore.editingName].
class GitRemoteFormWidget extends StatelessWidget {
  const GitRemoteFormWidget({
    super.key,
    required this.store,
    required this.onSubmit,
    required this.onCancelEditing,
  });

  final GitRemotesStore store;
  final VoidCallback onSubmit;
  final VoidCallback onCancelEditing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = store.editingName != null;
    final isEnabled = store.isSubmitting == false;

    return Form(
      key: store.formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          SizedBox(
            width: 140,
            child: TextFormField(
              controller: store.nameController,
              enabled: isEnabled,
              decoration: InputDecoration(labelText: l10n.name),
              validator: (name) {
                final trimmedName = name?.trim() ?? '';

                if (trimmedName.isEmpty) {
                  return l10n.name_cannot_be_empty;
                }

                return trimmedName.contains(' ')
                    ? l10n.no_spaces_in_the_name
                    : null;
              },
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: store.urlController,
              enabled: isEnabled,
              decoration: InputDecoration(
                labelText: l10n.url,
                hintText: 'git@github.com:you/project.git',
              ),
              validator: (url) {
                final isEmpty = url?.trim().isEmpty ?? true;

                return isEmpty ? l10n.url_cannot_be_empty : null;
              },
              onFieldSubmitted: (_) => onSubmit(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton(
              onPressed: isEnabled ? onSubmit : null,
              child: Text(isEditing ? l10n.save : l10n.add_remote),
            ),
          ),
          if (isEditing)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: IconButton(
                tooltip: l10n.cancel,
                onPressed: isEnabled ? onCancelEditing : null,
                icon: const Icon(Icons.close),
              ),
            ),
        ],
      ),
    );
  }
}
