import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class FlutterRunControlsWidget extends StatelessWidget {
  const FlutterRunControlsWidget({
    super.key,
    required this.isRunning,
    required this.onKey,
    required this.onRunAgain,
  });

  final bool isRunning;
  final ValueSetter<String> onKey;
  final VoidCallback onRunAgain;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            FilledButton.tonalIcon(
              onPressed: isRunning ? () => onKey('r') : null,
              icon: const Icon(Icons.bolt),
              label: Text(context.l10n.hot_reload),
            ),
            OutlinedButton.icon(
              onPressed: isRunning ? () => onKey('R') : null,
              icon: const Icon(Icons.restart_alt),
              label: Text(context.l10n.hot_restart),
            ),
            IconButton(
              tooltip: context.l10n.open_devtools,
              onPressed: isRunning ? () => onKey('v') : null,
              icon: const Icon(Icons.developer_mode),
            ),
            IconButton(
              tooltip: context.l10n.quit,
              onPressed: isRunning ? () => onKey('q') : null,
              icon: const Icon(Icons.stop_circle_outlined),
            ),
            IconButton(
              tooltip: context.l10n.run_again,
              onPressed: onRunAgain,
              icon: const Icon(Icons.replay),
            ),
          ],
        ),
      ),
    );
  }
}
