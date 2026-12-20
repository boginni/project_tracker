import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'controller/shell_rail_destination_enum.dart';
import 'controller/shell_tab_enum.dart';

/// The tabs kept for later, behind the rail's others destination.
class ShellOthersBar extends StatelessWidget {
  const ShellOthersBar({
    super.key,
    required this.tab,
    required this.onSelected,
  });

  final ShellTabEnum tab;
  final ValueSetter<ShellTabEnum> onSelected;

  @override
  Widget build(BuildContext context) {
    String labelOf(ShellTabEnum otherTab) => switch (otherTab) {
      ShellTabEnum.workspaces => context.l10n.workspaces,
      ShellTabEnum.harness => context.l10n.harness,
      ShellTabEnum.features => context.l10n.features,
      ShellTabEnum.principles => context.l10n.principles,
      ShellTabEnum.proposals => context.l10n.proposals,
      ShellTabEnum.syncs => context.l10n.sync,
      ShellTabEnum.versions => context.l10n.versions,
      ShellTabEnum.projects => context.l10n.projects,
      ShellTabEnum.agents => context.l10n.agents,
    };

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final otherTab in ShellTabEnum.values)
            if (otherTab.destination == ShellRailDestinationEnum.others)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(labelOf(otherTab)),
                  selected: otherTab == tab,
                  onSelected: (_) => onSelected(otherTab),
                ),
              ),
        ],
      ),
    );
  }
}
