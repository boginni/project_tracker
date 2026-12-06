import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class RemoveProjectDialog extends StatelessWidget {
  const RemoveProjectDialog({
    super.key,
    required this.projectName,
  });

  final String projectName;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.remove_project),
      content: Text(
        context.l10n.stop_tracking_x_files_not_deleted(projectName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.remove),
        ),
      ],
    );
  }
}
