import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SyncRefactorsComponent extends StatelessWidget {
  const SyncRefactorsComponent({
    super.key,
    required this.refactorCount,
    required this.selectedCount,
    required this.onToggleAll,
    required this.onStart,
  });

  final int refactorCount;
  final int selectedCount;
  final VoidCallback onToggleAll;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            context.l10n.x_need_refactor(refactorCount),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        TextButton(
          onPressed: onToggleAll,
          child: Text(context.l10n.select_all),
        ),
        FilledButton.icon(
          onPressed: selectedCount == 0 ? null : onStart,
          icon: const Icon(Icons.construction),
          label: Text(
            context.l10n.refactor_x_projects(
              selectedCount,
            ),
          ),
        ),
      ],
    );
  }
}
