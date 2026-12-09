import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/new_principle_store.dart';

class NewPrincipleDialog extends StatelessWidget {
  const NewPrincipleDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final NewPrincipleStore store;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.createdPrincipleId case final id?) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.of(context).pop(id);
            }
          });
        }

        final isSubmitting = store.isSubmitting;

        return AlertDialog(
          title: Text(context.l10n.new_principle),
          content: SizedBox(
            width: 480,
            child: Form(
              key: store.formKey,
              child: TextFormField(
                controller: store.titleController,
                autofocus: true,
                enabled: !isSubmitting,
                onFieldSubmitted: (_) => onSubmit(),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? context.l10n.title_cannot_be_empty
                    : null,
                decoration: InputDecoration(
                  labelText: context.l10n.title,
                  hintText: context.l10n.the_store_holds_the_state,
                  errorText: store.failure?.toString(),
                ),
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
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
