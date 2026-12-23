import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/run_option_kind_enum.dart';
import '../controllers/run_options_editor_store.dart';
import 'run_option_file_field_widget.dart';
import 'run_option_kind_label_widget.dart';
import 'run_option_logo_widget.dart';

/// The chosen run option's fields, which depend on its kind.
class RunOptionEditorWidget extends StatelessWidget {
  const RunOptionEditorWidget({
    super.key,
    required this.store,
    required this.onPickEntryPoint,
    required this.onPickEnvFile,
    required this.onPickWorkingDirectory,
    required this.onToggleMember,
  });

  final RunOptionsEditorStore store;
  final VoidCallback onPickEntryPoint;
  final VoidCallback onPickEnvFile;
  final VoidCallback onPickWorkingDirectory;
  final ValueSetter<String> onToggleMember;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final option = store.selectedOption;
    final textTheme = Theme.of(context).textTheme;

    if (option == null) {
      return Center(child: Text(l10n.choose_a_run_option_or_add_one));
    }

    final kind = option.kind;
    final isDart =
        kind == RunOptionKindEnum.flutter || kind == RunOptionKindEnum.dart;
    final isShell = kind == RunOptionKindEnum.shell;

    if (option.isGroup) {
      return ListView(
        key: ValueKey(store.selectedIndex),
        padding: const EdgeInsets.all(16),
        children: [
          RunOptionKindLabelWidget(kind: kind, style: textTheme.labelLarge),
          const SizedBox(height: 12),
          TextField(
            controller: store.nameController,
            decoration: InputDecoration(labelText: l10n.name),
          ),
          const SizedBox(height: 16),
          Text(l10n.runs_these_together, style: textTheme.labelLarge),
          for (final other in store.options)
            if (other.isGroup == false)
              CheckboxListTile(
                value: option.members.contains(other.name),
                onChanged: (isChecked) => onToggleMember(other.name),
                secondary: RunOptionLogoWidget(kind: other.kind),
                title: Text(other.name),
                controlAffinity: ListTileControlAffinity.leading,
              ),
          const SizedBox(height: 16),
          Text(
            l10n.a_group_runs_its_options_message,
            style: textTheme.bodySmall,
          ),
        ],
      );
    }

    return ListView(
      key: ValueKey(store.selectedIndex),
      padding: const EdgeInsets.all(16),
      children: [
        RunOptionKindLabelWidget(kind: kind, style: textTheme.labelLarge),
        const SizedBox(height: 12),
        TextField(
          controller: store.nameController,
          decoration: InputDecoration(labelText: l10n.name),
        ),
        const SizedBox(height: 16),
        if (isShell)
          TextField(
            controller: store.commandController,
            minLines: 1,
            maxLines: 4,
            style: textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
            decoration: InputDecoration(labelText: l10n.command),
          )
        else ...[
          RunOptionFileFieldWidget(
            label: l10n.entry_point,
            controller: store.entryPointController,
            files: isDart ? store.files.dartFiles : store.files.pythonFiles,
            onPick: onPickEntryPoint,
          ),
          const SizedBox(height: 16),
          RunOptionFileFieldWidget(
            label: l10n.env_file,
            controller: store.envFileController,
            files: store.files.envFiles,
            onPick: onPickEnvFile,
          ),
        ],
        const SizedBox(height: 16),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: TextField(
                controller: store.workingDirectoryController,
                decoration: InputDecoration(
                  labelText: l10n.working_directory,
                  hintText: l10n.empty_uses_the_entry_points_package_folder,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.choose_a_folder,
              onPressed: onPickWorkingDirectory,
              icon: const Icon(Icons.folder_open_outlined),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: store.argumentsController,
          style: textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
          decoration: InputDecoration(labelText: l10n.additional_run_arguments),
        ),
        const SizedBox(height: 16),
        Text(
          switch (kind) {
            RunOptionKindEnum.flutter =>
              l10n.flutter_runs_on_the_project_device_message,
            RunOptionKindEnum.dart =>
              l10n.dart_env_file_becomes_environment_variables_message,
            RunOptionKindEnum.python =>
              l10n.python_env_file_becomes_environment_message,
            RunOptionKindEnum.shell ||
            RunOptionKindEnum.group => l10n.runs_in_the_project_folder_message,
          },
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}
