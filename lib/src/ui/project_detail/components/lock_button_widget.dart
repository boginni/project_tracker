import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class LockButtonWidget extends StatelessWidget {
  const LockButtonWidget({
    super.key,
    required this.isLocked,
    required this.onToggle,
  });

  final bool isLocked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isLocked
          ? context.l10n.unlock_so_it_can_be_selected
          : context.l10n.lock_so_it_cannot_be_selected,
      isSelected: isLocked,
      onPressed: onToggle,
      icon: const Icon(Icons.lock_open_outlined),
      selectedIcon: const Icon(Icons.lock),
    );
  }
}
