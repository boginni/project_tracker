import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class StartSyncComponent extends StatelessWidget {
  const StartSyncComponent({
    super.key,
    required this.agentCount,
    required this.minutes,
    required this.isStarting,
    required this.onStart,
  });

  final int agentCount;
  final int minutes;
  final bool isStarting;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Text(
              agentCount == 0
                  ? context.l10n.pick_the_projects_to_check
                  : context.l10n.x_agents_roughly_y_min_in_parallel(
                      agentCount,
                      minutes,
                    ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          FilledButton.icon(
            onPressed: agentCount == 0 || isStarting ? null : onStart,
            icon: const Icon(Icons.play_arrow),
            label: Text(context.l10n.start_sync),
          ),
        ],
      ),
    );
  }
}
