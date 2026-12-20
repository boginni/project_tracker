import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../controllers/new_project_store.dart';

class NewProjectFormComponent extends StatelessWidget {
  const NewProjectFormComponent({
    super.key,
    required this.store,
    required this.state,
    required this.submitError,
    required this.onParentChanged,
  });

  final NewProjectStore store;
  final NewProjectStoreSuccessState state;
  final String? submitError;
  final ValueChanged<String?> onParentChanged;

  @override
  Widget build(BuildContext context) {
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
              errorText: submitError,
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: store.parent,
            decoration: InputDecoration(
              labelText: context.l10n.based_on,
            ),
            validator: (value) =>
                value == null ? context.l10n.choose_a_setup_or_group : null,
            items: [
              for (final node in state.tree.setups) ...[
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
            ],
            onChanged: state.isSubmitting ? null : onParentChanged,
          ),
          if (state.isSubmitting) const LinearProgressIndicator(),
        ],
      ),
    );
  }

  String? nameValidator(BuildContext context, String? typedName) {
    final name = typedName?.trim() ?? '';

    if (name.isEmpty) {
      return context.l10n.name_cannot_be_empty;
    }

    if (RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) == false) {
      return context.l10n.use_lowercase_letters_digits_underscore;
    }

    return null;
  }
}
