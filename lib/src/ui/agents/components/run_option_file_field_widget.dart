import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// A file of the project to pick from a list, or to type.
class RunOptionFileFieldWidget extends StatelessWidget {
  const RunOptionFileFieldWidget({
    super.key,
    required this.label,
    required this.controller,
    required this.files,
    required this.onPick,
  });

  final String label;

  final TextEditingController controller;

  /// Relative to the project's folder.
  final List<String> files;

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: DropdownMenu<String>(
            controller: controller,
            expandedInsets: EdgeInsets.zero,
            requestFocusOnTap: true,
            label: Text(label),
            dropdownMenuEntries: [
              for (final file in files)
                DropdownMenuEntry(value: file, label: file),
            ],
          ),
        ),
        IconButton(
          tooltip: context.l10n.choose_a_file,
          onPressed: onPick,
          icon: const Icon(Icons.folder_open_outlined),
        ),
      ],
    );
  }
}
