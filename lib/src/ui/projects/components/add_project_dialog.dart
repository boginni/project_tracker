import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';
import '../controllers/add_project_store.dart';

class AddProjectDialog extends StatelessWidget {
  const AddProjectDialog({
    super.key,
    required this.store,
    required this.onSubmit,
    required this.onBrowse,
  });

  final AddProjectStore store;
  final VoidCallback onSubmit;
  final VoidCallback onBrowse;

  String failureToString(BuildContext context, Failure failure) {
    return switch (failure) {
      ProjectFolderNotFoundFailure() => context.l10n.folder_not_found,
      ProjectAlreadyTrackedFailure(:final name) =>
        context.l10n.x_is_already_tracked(name),
      _ => context.l10n.unknown_error,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.isAdded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && (ModalRoute.isCurrentOf(context) ?? false)) {
              Navigator.of(context).pop();
            }
          });
        }

        final isLoading = store.isSubmitting;

        return AlertDialog(
          title: Text(context.l10n.add_project),
          content: SizedBox(
            width: 480,
            child: Form(
              key: store.formKey,
              child: TextFormField(
                controller: store.pathController,
                autofocus: true,
                enabled: !isLoading,
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? context.l10n.path_cannot_be_empty
                    : null,
                onFieldSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  labelText: context.l10n.project_folder_path,
                  hintText: '~/StudioProjects/my_app',
                  suffixIcon: IconButton(
                    tooltip: context.l10n.choose_folder,
                    onPressed: isLoading ? null : onBrowse,
                    icon: const Icon(Icons.folder_open),
                  ),
                  errorText: switch (store.failure) {
                    final failure? => failureToString(context, failure),
                    null => null,
                  },
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: isLoading ? null : onSubmit,
              child: Text(context.l10n.add),
            ),
          ],
        );
      },
    );
  }
}
