import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/agents_store.dart';
import 'agents_section_title_widget.dart';
import 'other_agents_tile_widget.dart';

/// The agents not on a project card: outside the app, and started by broadcasts.
class OtherAgentsComponent extends StatelessWidget {
  const OtherAgentsComponent({
    super.key,
    required this.state,
    required this.outsideCount,
    required this.broadcastCount,
    required this.onShowOutside,
    required this.onShowBroadcasts,
    required this.onRetry,
  });

  final AgentsStoreState state;
  final int outsideCount;
  final int broadcastCount;
  final VoidCallback onShowOutside;
  final VoidCallback onShowBroadcasts;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AgentsSectionTitleWidget(title: l10n.other_agents),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            switch (state) {
              AgentsStoreInitialState() ||
              AgentsStoreLoadingState() => OtherAgentsTileWidget(
                icon: Icons.open_in_new,
                label: l10n.looking_for_agents,
                isLoading: true,
                onTap: null,
              ),
              AgentsStoreFailureState(:final failure) => OtherAgentsTileWidget(
                icon: Icons.error_outline,
                label: failure.toString(),
                onTap: onRetry,
              ),
              AgentsStoreSuccessState() => OtherAgentsTileWidget(
                icon: Icons.open_in_new,
                label: l10n.x_agents_outside_the_app(outsideCount),
                onTap: outsideCount == 0 ? null : onShowOutside,
              ),
            },
            OtherAgentsTileWidget(
              icon: Icons.campaign_outlined,
              label: l10n.x_agents_from_broadcasts(broadcastCount),
              onTap: broadcastCount == 0 ? null : onShowBroadcasts,
            ),
          ],
        ),
      ],
    );
  }
}
