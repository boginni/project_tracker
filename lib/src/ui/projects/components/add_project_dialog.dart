import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';
import '../controllers/add_project_store.dart';

class AddProjectDialog extends StatefulWidget {
  const AddProjectDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final AddProjectStore store;
  final ValueSetter<String> onSubmit;

  @override
  State<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<AddProjectDialog> {
  final formKey = GlobalKey<FormState>();
  final pathController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.store.addListener(onStoreChanged);
  }

  @override
  void dispose() {
    widget.store.removeListener(onStoreChanged);
    pathController.dispose();
    super.dispose();
  }

  void onStoreChanged() {
    if (widget.store.state is AddProjectStoreSuccessState && mounted) {
      Navigator.of(context).pop();
    }
  }

  void submit() {
    if (formKey.currentState?.validate() ?? false) {
      widget.onSubmit(pathController.text);
    }
  }

  String? pathValidator(String? value) {
    if (value?.trim().isEmpty ?? true) {
      return context.l10n.path_cannot_be_empty;
    }

    return null;
  }

  String failureToString(Failure failure) {
    return switch (failure) {
      ProjectFolderNotFoundFailure() => context.l10n.folder_not_found,
      ProjectAlreadyTrackedFailure(:final name) =>
        context.l10n.x_is_already_tracked(name),
      _ => context.l10n.unknown_error,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.store,
      builder: (context, state, child) {
        final isLoading = state is AddProjectStoreLoadingState;

        return AlertDialog(
          title: Text(context.l10n.add_project),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: TextFormField(
                controller: pathController,
                autofocus: true,
                enabled: !isLoading,
                validator: pathValidator,
                onFieldSubmitted: (_) => submit(),
                decoration: InputDecoration(
                  labelText: context.l10n.project_folder_path,
                  hintText: '~/StudioProjects/my_app',
                  errorText: switch (state) {
                    AddProjectStoreFailureState(:final failure) =>
                      failureToString(failure),
                    _ => null,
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
              onPressed: isLoading ? null : submit,
              child: Text(context.l10n.add),
            ),
          ],
        );
      },
    );
  }
}
