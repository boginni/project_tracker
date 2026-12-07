import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/harness_proposal_entity.dart';
import 'proposal_status_chip.dart';

class ProposalTile extends StatelessWidget {
  const ProposalTile({
    super.key,
    required this.proposal,
    required this.onTap,
  });

  final HarnessProposalEntity proposal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.description_outlined),
        title: Text(proposal.title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ProposalStatusChip(status: proposal.status),
              if (proposal.createdAt case final createdAt?)
                StatusChipWidget(
                  label: context.l10n.created_x(
                    DateFormat.yMMMd(locale).format(createdAt),
                  ),
                  tone: StatusToneEnum.neutral,
                ),
              if (proposal.ruleId case final ruleId?)
                StatusChipWidget(
                  label: ruleId,
                  tone: StatusToneEnum.neutral,
                  icon: Icons.rule,
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
