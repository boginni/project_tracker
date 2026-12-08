import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class TerminalSessionTab extends StatelessWidget {
  const TerminalSessionTab({
    super.key,
    required this.title,
    this.icon,
    required this.isActive,
    required this.exitCode,
    required this.onSelect,
    required this.onClose,
  });

  final String title;
  final IconData? icon;
  final bool isActive;
  final int? exitCode;
  final VoidCallback onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final exitCode = this.exitCode;

    return Material(
      color: isActive ? colorScheme.secondaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon case final icon?)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(icon, size: 16),
                ),
              Text(
                exitCode == null
                    ? title
                    : '$title · ${context.l10n.exited_x(exitCode)}',
                style: TextStyle(
                  color: exitCode == null ? null : colorScheme.outline,
                ),
              ),
              IconButton(
                tooltip: context.l10n.close_terminal,
                iconSize: 16,
                visualDensity: VisualDensity.compact,
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
