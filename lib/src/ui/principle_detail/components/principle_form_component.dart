import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/principle_group_entity.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';

class PrincipleFormComponent extends StatelessWidget {
  const PrincipleFormComponent({
    super.key,
    required this.formKey,
    required this.titleController,
    required this.statementController,
    required this.explanationController,
    required this.implementationController,
    required this.exceptionsController,
    required this.status,
    required this.groups,
    required this.groupId,
    required this.isSaving,
    required this.onStatusChanged,
    required this.onGroupChanged,
    required this.onSave,
    required this.onCancel,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController statementController;
  final TextEditingController explanationController;
  final TextEditingController implementationController;
  final TextEditingController exceptionsController;
  final PrincipleStatusEnum status;
  final List<PrincipleGroupEntity> groups;
  final String? groupId;
  final bool isSaving;
  final ValueSetter<PrincipleStatusEnum> onStatusChanged;
  final ValueSetter<String?> onGroupChanged;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final monospace = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontFamily: 'monospace',
      height: 1.5,
    );

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: titleController,
            enabled: !isSaving,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? context.l10n.title_cannot_be_empty
                : null,
            decoration: InputDecoration(
              labelText: context.l10n.title,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<PrincipleStatusEnum>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: PrincipleStatusEnum.active,
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(context.l10n.active),
              ),
              ButtonSegment(
                value: PrincipleStatusEnum.inactive,
                icon: const Icon(Icons.science_outlined),
                label: Text(context.l10n.under_analysis),
              ),
            ],
            selected: {status},
            onSelectionChanged: (selected) => onStatusChanged(selected.single),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: groupId,
            decoration: InputDecoration(
              labelText: context.l10n.group,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(child: Text(context.l10n.no_group)),
              for (final group in groups)
                DropdownMenuItem(value: group.id, child: Text(group.title)),
            ],
            onChanged: isSaving ? null : onGroupChanged,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: statementController,
            enabled: !isSaving,
            minLines: 2,
            maxLines: null,
            decoration: InputDecoration(
              labelText: context.l10n.you_said,
              helperText: context.l10n.the_idea_in_your_own_words,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: explanationController,
            enabled: !isSaving,
            minLines: 5,
            maxLines: null,
            style: monospace,
            decoration: InputDecoration(
              labelText: context.l10n.why_it_exists,
              helperText: context.l10n.markdown,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: implementationController,
            enabled: !isSaving,
            minLines: 5,
            maxLines: null,
            style: monospace,
            decoration: InputDecoration(
              labelText: context.l10n.where_claude_md_reflects_it,
              helperText: context.l10n.quote_the_lines_that_follow_from_it,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: exceptionsController,
            enabled: !isSaving,
            minLines: 3,
            maxLines: null,
            style: monospace,
            decoration: InputDecoration(
              labelText: context.l10n.exceptions,
              helperText: context.l10n.when_it_is_fine_not_to_follow_it,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: isSaving ? null : onCancel,
                child: Text(context.l10n.cancel),
              ),
              FilledButton.icon(
                onPressed: isSaving ? null : onSave,
                icon: const Icon(Icons.save_outlined),
                label: Text(context.l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
