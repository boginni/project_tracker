import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../controllers/new_project_store.dart';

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

  String? nameValidator(BuildContext context, String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return context.l10n.name_cannot_be_empty;
    }

    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name)) {
      return context.l10n.use_lowercase_letters_digits_underscore;
    }

    return null;
  }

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

  List<DropdownMenuItem<String>> parentItems(HarnessTreeEntity tree) {
    return [
      for (final node in tree.setups) ...[
        DropdownMenuItem(
          value: 'setup:${node.setup.id}',
          child: Text(node.setup.name),
        ),
        for (final group in node.groups)
          DropdownMenuItem(
            value: 'group:${group.group.id}',
            child: Text('${node.setup.name} › ${group.group.name}'),
          ),
      ],
    ];
  }

  Widget buildForm(BuildContext context, NewProjectStoreSuccessState state) {
    final submitFailure = state.submitFailure;

    return Form(
      key: store.formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          TextFormField(
            controller: store.nameController,
            autofocus: true,
            enabled: !state.isSubmitting,
            validator: (value) => nameValidator(context, value),
            decoration: InputDecoration(
              labelText: context.l10n.project_name,
              hintText: 'my_app',
              errorText: submitFailure == null
                  ? null
                  : failureToString(context, submitFailure),
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: store.parent,
            decoration: InputDecoration(
              labelText: context.l10n.based_on,
            ),
            validator: (value) =>
                value == null ? context.l10n.choose_a_setup_or_group : null,
            items: parentItems(state.tree),
            onChanged: state.isSubmitting ? null : onParentChanged,
          ),
          if (state.isSubmitting) const LinearProgressIndicator(),
        ],
      ),
    );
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
              NewProjectStoreSuccessState() => buildForm(context, state),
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
