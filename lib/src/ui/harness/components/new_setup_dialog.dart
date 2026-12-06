import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/layer_form_store.dart';
import 'layer_failure_text.dart';

class NewSetupDialog extends StatelessWidget {
  const NewSetupDialog({
    super.key,
    required this.store,
    required this.onSubmit,
  });

  final LayerFormStore store;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, state, child) {
        if (state is LayerFormStoreSuccessState) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && (ModalRoute.isCurrentOf(context) ?? false)) {
              Navigator.of(context).pop();
            }
          });
        }

        final isLoading = state is LayerFormStoreLoadingState;

        return AlertDialog(
          title: Text(context.l10n.new_setup),
          content: SizedBox(
            width: 520,
            child: Form(
              key: store.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Text(context.l10n.add_template_project_as_setup),
                  TextFormField(
                    controller: store.pathController,
                    autofocus: true,
                    enabled: !isLoading,
                    onFieldSubmitted: (_) => onSubmit(),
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
              onPressed: isLoading ? null : onSubmit,
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
