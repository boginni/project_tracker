import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SecretsListDialog extends StatelessWidget {
  const SecretsListDialog({super.key, required this.paths});

  final List<String> paths;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.secrets),
      scrollable: true,
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            for (final path in paths)
              SelectableText(
                'secrets/$path',
                style: const TextStyle(fontFamily: 'monospace'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
