import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/add_proposal_store.dart';

class AddProposalDialog extends StatelessWidget {
  const AddProposalDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final AddProposalStore store;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, state, child) {
        if (state is AddProposalStoreAddedState) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.of(context).pop(state.id);
            }
          });
        }

        final isSubmitting = state is AddProposalStoreSubmittingState;

        return AlertDialog(
          title: Text(context.l10n.add_proposal),
          content: SizedBox(
            width: 480,
            child: Form(
              key: store.formKey,
              child: TextFormField(
                controller: store.pathController,
                autofocus: true,
                enabled: !isSubmitting,
                onFieldSubmitted: (_) => onSubmit(),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? context.l10n.path_cannot_be_empty
                    : null,
                decoration: InputDecoration(
                  labelText: context.l10n.markdown_file_path,
                  hintText: '/home/me/StudioProjects/app/proposal.md',
                  errorText: switch (state) {
                    AddProposalStoreFailureState(:final failure) =>
                      failure.toString(),
                    _ => null,
                  },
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
              child: Text(context.l10n.add),
            ),
          ],
        );
      },
    );
  }
}
