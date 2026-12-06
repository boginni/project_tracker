import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_setup_entity.dart';
import '../controllers/layer_form_store.dart';
import 'layer_failure_text.dart';

class NewGroupDialog extends StatefulWidget {
  const NewGroupDialog({
    super.key,
    required this.store,
    required this.setups,
    required this.onSubmit,
  });

  final LayerFormStore store;
  final List<HarnessSetupEntity> setups;
  final void Function(String name, String setupId) onSubmit;

  @override
  State<NewGroupDialog> createState() => _NewGroupDialogState();
}

class _NewGroupDialogState extends State<NewGroupDialog> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  late String? setupId = widget.setups.firstOrNull?.id;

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
    if (widget.store.state is LayerFormStoreSuccessState && mounted) {
      Navigator.of(context).pop();
    }
  }

  void submit() {
    final setupId = this.setupId;

    if ((formKey.currentState?.validate() ?? false) && setupId != null) {
      widget.onSubmit(nameController.text, setupId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.store,
      builder: (context, state, child) {
        final isLoading = state is LayerFormStoreLoadingState;

        return AlertDialog(
          title: Text(context.l10n.new_group),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  TextFormField(
                    controller: nameController,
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
                    initialValue: setupId,
                    decoration: InputDecoration(labelText: context.l10n.setup),
                    items: [
                      for (final setup in widget.setups)
                        DropdownMenuItem(
                          value: setup.id,
                          child: Text(setup.name),
                        ),
                    ],
                    onChanged: isLoading
                        ? null
                        : (value) => setState(() => setupId = value),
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
              onPressed: isLoading || setupId == null ? null : submit,
              child: Text(context.l10n.create),
            ),
          ],
        );
      },
    );
  }
}
