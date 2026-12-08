import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/quick_commit_store.dart';

class QuickCommitDialog extends StatelessWidget {
  const QuickCommitDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final QuickCommitStore store;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final results = store.results;
        final isSubmitting = store.isSubmitting;

        return AlertDialog(
          title: Text(context.l10n.one_message_for_all),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  context.l10n.commits_all_changes_in_x(
                    store.projectNames.join(', '),
                  ),
                ),
                if (results == null)
                  Form(
                    key: store.formKey,
                    child: TextFormField(
                      controller: store.messageController,
                      autofocus: true,
                      enabled: !isSubmitting,
                      onFieldSubmitted: (_) => onSubmit(),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? context.l10n.message_cannot_be_empty
                          : null,
                      decoration: InputDecoration(
                        labelText: context.l10n.commit_message,
                      ),
                    ),
                  )
                else
                  for (final result in results)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        result.isSuccess ? Icons.check : Icons.error_outline,
                      ),
                      title: Text(result.projectName),
                      subtitle: SelectableText(result.output),
                    ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(
                results == null ? context.l10n.cancel : context.l10n.close,
              ),
            ),
            if (results == null)
              FilledButton(
                onPressed: isSubmitting ? null : onSubmit,
                child: Text(context.l10n.commit),
              ),
          ],
        );
      },
    );
  }
}
