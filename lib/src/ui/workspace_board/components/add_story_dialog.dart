import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/add_story_store.dart';

class AddStoryDialog extends StatelessWidget {
  const AddStoryDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final AddStoryStore store;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.addedStoryId case final id?) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.of(context).pop(id);
            }
          });
        }

        final isSubmitting = store.isSubmitting;

        return AlertDialog(
          title: Text(context.l10n.new_story),
          content: SizedBox(
            width: 560,
            child: Form(
              key: store.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  TextFormField(
                    controller: store.titleController,
                    autofocus: true,
                    enabled: !isSubmitting,
                    validator: (value) => (value?.trim().isEmpty ?? true)
                        ? context.l10n.title_cannot_be_empty
                        : null,
                    decoration: InputDecoration(
                      labelText: context.l10n.title,
                    ),
                  ),
                  TextFormField(
                    controller: store.requestController,
                    enabled: !isSubmitting,
                    minLines: 5,
                    maxLines: 12,
                    decoration: InputDecoration(
                      labelText: context.l10n.what_you_want,
                      hintText: context.l10n.what_you_want_hint,
                      alignLabelWithHint: true,
                      errorText: store.failure?.toString(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: Text(context.l10n.add),
            ),
          ],
        );
      },
    );
  }
}
