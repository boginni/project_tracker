import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/principle_group_store.dart';

class PrincipleGroupDialog extends StatelessWidget {
  const PrincipleGroupDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final PrincipleGroupStore store;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.isDone) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.of(context).pop(true);
            }
          });
        }

        final isSubmitting = store.isSubmitting;

        return AlertDialog(
          title: Text(
            store.editingGroupId == null
                ? context.l10n.new_group
                : context.l10n.edit_group,
          ),
          content: SizedBox(
            width: 520,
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
                      errorText: store.failure?.toString(),
                    ),
                  ),
                  TextFormField(
                    controller: store.descriptionController,
                    enabled: !isSubmitting,
                    minLines: 3,
                    maxLines: null,
                    decoration: InputDecoration(
                      labelText: context.l10n.description,
                      helperText:
                          context.l10n.what_these_principles_have_in_common,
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
              child: Text(context.l10n.save),
            ),
          ],
        );
      },
    );
  }
}
