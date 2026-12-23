import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChatRenameFieldWidget extends StatelessWidget {
  const ChatRenameFieldWidget({
    super.key,
    required this.controller,
    required this.onRename,
    required this.onCancel,
  });

  final TextEditingController controller;
  final VoidCallback onRename;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onCancel},
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              style: Theme.of(context).textTheme.labelMedium,
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.chat_name,
              ),
              onSubmitted: (name) => onRename(),
            ),
          ),
          IconButton(
            tooltip: l10n.rename,
            visualDensity: VisualDensity.compact,
            onPressed: onRename,
            icon: const Icon(Icons.check),
          ),
          IconButton(
            tooltip: l10n.cancel,
            visualDensity: VisualDensity.compact,
            onPressed: onCancel,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
