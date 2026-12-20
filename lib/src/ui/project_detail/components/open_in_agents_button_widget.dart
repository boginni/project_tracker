import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class OpenInAgentsButtonWidget extends StatelessWidget {
  const OpenInAgentsButtonWidget({
    super.key,
    required this.isOpen,
    required this.onToggle,
  });

  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: isOpen
          ? OutlinedButton.icon(
              onPressed: onToggle,
              icon: const Icon(Icons.close),
              label: Text(context.l10n.close_in_agents),
            )
          : FilledButton.tonalIcon(
              onPressed: onToggle,
              icon: const Icon(Icons.push_pin_outlined),
              label: Text(context.l10n.open),
            ),
    );
  }
}
