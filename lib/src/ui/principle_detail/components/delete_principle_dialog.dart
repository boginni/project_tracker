import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class DeletePrincipleDialog extends StatelessWidget {
  const DeletePrincipleDialog({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.delete_principle),
      content: Text(context.l10n.delete_x_this_cannot_be_undone(title)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.delete),
        ),
      ],
    );
  }
}
