import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class RulesEmptyComponent extends StatelessWidget {
  const RulesEmptyComponent({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              context.l10n.no_rules_yet,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              context.l10n.open_terminal_run_claude_describe_rule,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
