import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/dto/params/create_project_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../controllers/new_project_store.dart';

class NewProjectDialog extends StatefulWidget {
  const NewProjectDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final NewProjectStore store;
  final ValueSetter<CreateProjectParamsEntity> onSubmit;

  @override
  State<NewProjectDialog> createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends State<NewProjectDialog> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  String? selectedParent;

  @override
  void initState() {
    super.initState();
    widget.store.addListener(onStoreChanged);
  }

  @override
  void dispose() {
    widget.store.removeListener(onStoreChanged);
    nameController.dispose();
    super.dispose();
  }

  void onStoreChanged() {
    if (widget.store.state case NewProjectStoreCreatedState(
      :final projectName,
    ) when mounted) {
      Navigator.of(context).pop(projectName);
    }
  }

  void submit() {
    final parent = selectedParent;

    if (!(formKey.currentState?.validate() ?? false) || parent == null) {
      return;
    }

    final [kind, id] = parent.split(':');

    widget.onSubmit(
      CreateProjectParamsEntity(
        name: nameController.text,
        setupId: kind == 'setup' ? id : null,
        groupId: kind == 'group' ? id : null,
      ),
    );
  }

  String? nameValidator(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return context.l10n.name_cannot_be_empty;
    }

    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name)) {
      return context.l10n.use_lowercase_letters_digits_underscore;
    }

    return null;
  }

  String failureToString(Failure failure) {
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.store,
      builder: (context, state, child) {
        final tree = switch (state) {
          NewProjectStoreReadyState(:final tree) => tree,
          NewProjectStoreSubmittingState(:final tree) => tree,
          _ => null,
        };
        final isBusy = tree == null || state is NewProjectStoreSubmittingState;
        final failure = switch (state) {
          NewProjectStoreReadyState(:final failure?) => failure,
          _ => null,
        };

        return AlertDialog(
          title: Text(context.l10n.new_project),
          content: SizedBox(
            width: 480,
            child: tree == null
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        TextFormField(
                          controller: nameController,
                          autofocus: true,
                          enabled: !isBusy,
                          validator: nameValidator,
                          decoration: InputDecoration(
                            labelText: context.l10n.project_name,
                            hintText: 'my_app',
                            errorText: failure == null
                                ? null
                                : failureToString(failure),
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: selectedParent,
                          decoration: InputDecoration(
                            labelText: context.l10n.based_on,
                          ),
                          validator: (value) => value == null
                              ? context.l10n.choose_a_setup_or_group
                              : null,
                          items: parentItems(tree),
                          onChanged: isBusy
                              ? null
                              : (value) =>
                                    setState(() => selectedParent = value),
                        ),
                        if (state is NewProjectStoreSubmittingState)
                          const LinearProgressIndicator(),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: state is NewProjectStoreSubmittingState
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: isBusy ? null : submit,
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
