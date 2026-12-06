import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/layer_form_store.dart';
import 'layer_failure_text.dart';

class NewSetupDialog extends StatefulWidget {
  const NewSetupDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final LayerFormStore store;
  final ValueSetter<String> onSubmit;

  @override
  State<NewSetupDialog> createState() => _NewSetupDialogState();
}

class _NewSetupDialogState extends State<NewSetupDialog> {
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
    if (widget.store.state is LayerFormStoreSuccessState && mounted) {
      Navigator.of(context).pop();
    }
  }

  void submit() {
    if (formKey.currentState?.validate() ?? false) {
      widget.onSubmit(pathController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.store,
      builder: (context, state, child) {
        final isLoading = state is LayerFormStoreLoadingState;

        return AlertDialog(
          title: Text(context.l10n.new_setup),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Text(context.l10n.add_template_project_as_setup),
                  TextFormField(
                    controller: pathController,
                    autofocus: true,
                    enabled: !isLoading,
                    onFieldSubmitted: (_) => submit(),
                    validator: (value) => (value?.trim().isEmpty ?? true)
                        ? context.l10n.path_cannot_be_empty
                        : null,
                    decoration: InputDecoration(
                      labelText: context.l10n.template_folder_path,
                      hintText: '~/StudioProjects/super_app_template',
                      errorText: switch (state) {
                        LayerFormStoreFailureState(:final failure) =>
                          layerFailureText(context, failure),
                        _ => null,
                      },
                    ),
                  ),
                ],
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
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
