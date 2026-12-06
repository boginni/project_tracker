import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_proposal_entity.dart';
import 'proposal_tile.dart';

class ProposalsSuccessComponent extends StatelessWidget {
  const ProposalsSuccessComponent({
    super.key,
    required this.proposals,
    required this.onTap,
  });

  final List<HarnessProposalEntity> proposals;
  final ValueSetter<HarnessProposalEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final proposal in proposals)
          ProposalTile(proposal: proposal, onTap: () => onTap(proposal)),
      ],
    );
  }
}
