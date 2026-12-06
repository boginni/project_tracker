import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class TerminalEmptyComponent extends StatelessWidget {
  const TerminalEmptyComponent({
    super.key,
    required this.failure,
    required this.onNewTerminal,
    required this.onAskClaude,
  });

  final Failure? failure;
  final VoidCallback onNewTerminal;
  final VoidCallback onAskClaude;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              failure == null
                  ? context.l10n.no_terminals_open
                  : context.l10n.could_not_start_terminal_x(failure),
              textAlign: TextAlign.center,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onAskClaude,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(context.l10n.ask_claude),
                ),
                OutlinedButton.icon(
                  onPressed: onNewTerminal,
                  icon: const Icon(Icons.terminal),
                  label: Text(context.l10n.new_terminal),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
