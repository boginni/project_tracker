import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_setup_entity.dart';
import '../controllers/layer_form_store.dart';
import 'layer_failure_text.dart';

class NewGroupDialog extends StatelessWidget {
  const NewGroupDialog({
    super.key,
    required this.store,
    required this.setups,
    required this.onSetupChanged,
    required this.onSubmit,
  });

  final LayerFormStore store;
  final List<HarnessSetupEntity> setups;
  final ValueChanged<String?> onSetupChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;

        if (state is LayerFormStoreSuccessState) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && (ModalRoute.isCurrentOf(context) ?? false)) {
              Navigator.of(context).pop();
            }
          });
        }

        final isLoading = state is LayerFormStoreLoadingState;

        return AlertDialog(
          title: Text(context.l10n.new_group),
          content: SizedBox(
            width: 480,
            child: Form(
              key: store.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  TextFormField(
                    controller: store.nameController,
                    autofocus: true,
                    enabled: !isLoading,
                    validator: (value) => (value?.trim().isEmpty ?? true)
                        ? context.l10n.name_cannot_be_empty
                        : null,
                    decoration: InputDecoration(
                      labelText: context.l10n.group_name,
                      hintText: 'music',
                      errorText: switch (state) {
                        LayerFormStoreFailureState(:final failure) =>
                          layerFailureText(context, failure),
                        _ => null,
                      },
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: store.setupId,
                    decoration: InputDecoration(labelText: context.l10n.setup),
                    items: [
                      for (final setup in setups)
                        DropdownMenuItem(
                          value: setup.id,
                          child: Text(setup.name),
                        ),
                    ],
                    onChanged: isLoading ? null : onSetupChanged,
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
              onPressed: isLoading || store.setupId == null ? null : onSubmit,
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
