import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';
import '../controllers/new_project_store.dart';
import 'new_project_form_component.dart';

class NewProjectDialog extends StatelessWidget {
  const NewProjectDialog({
    super.key,
    required this.store,
    required this.onParentChanged,
    required this.onSubmit,
  });

  final NewProjectStore store;
  final ValueChanged<String?> onParentChanged;
  final VoidCallback onSubmit;

  String failureToString(BuildContext context, Failure failure) {
    return switch (failure) {
      ProjectAlreadyTrackedFailure(:final name) =>
        context.l10n.x_is_already_tracked(name),
      ProjectFolderAlreadyExistsFailure(:final path) =>
        context.l10n.x_already_exists(path),
      TemplateNotFoundFailure() => context.l10n.template_folder_not_found,
      InvalidProjectNameFailure() =>
        context.l10n.use_lowercase_letters_digits_underscore,
      _ => failure.toString(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;

        if (state case NewProjectStoreSuccessState(
          :final createdProjectName?,
        )) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && (ModalRoute.isCurrentOf(context) ?? false)) {
              Navigator.of(context).pop(createdProjectName);
            }
          });
        }

        final isSubmitting = switch (state) {
          NewProjectStoreSuccessState(:final isSubmitting) => isSubmitting,
          _ => false,
        };

        final canSubmit = state is NewProjectStoreSuccessState && !isSubmitting;

        return AlertDialog(
          title: Text(context.l10n.new_project),
          content: SizedBox(
            width: 480,
            child: switch (state) {
              NewProjectStoreInitialState() => const SizedBox(height: 120),
              NewProjectStoreLoadingState() => const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              ),
              NewProjectStoreFailureState(:final failure) => SizedBox(
                height: 120,
                child: Center(child: Text(failureToString(context, failure))),
              ),
              NewProjectStoreSuccessState(:final submitFailure) =>
                NewProjectFormComponent(
                  store: store,
                  state: state,
                  submitError: submitFailure == null
                      ? null
                      : failureToString(context, submitFailure),
                  onParentChanged: onParentChanged,
                ),
            },
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: canSubmit ? onSubmit : null,
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
