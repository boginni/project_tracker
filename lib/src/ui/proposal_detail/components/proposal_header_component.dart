import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/harness_proposal_entity.dart';
import '../../../domain/dto/enums/proposal_status_enum.dart';
import '../../../domain/dto/enums/rule_scope_kind_enum.dart';

class ProposalHeaderComponent extends StatelessWidget {
  const ProposalHeaderComponent({
    super.key,
    required this.proposal,
    required this.onOpenRule,
    required this.onOpenVersion,
    required this.onAskClaudeToApply,
  });

  final HarnessProposalEntity proposal;
  final ValueSetter<String> onOpenRule;
  final ValueSetter<String> onOpenVersion;
  final VoidCallback onAskClaudeToApply;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          proposal.title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusChipWidget(
              label: switch (proposal.scopeKind) {
                RuleScopeKindEnum.all => context.l10n.all_projects,
                RuleScopeKindEnum.setup => context.l10n.setup_x(
                  proposal.scopeId ?? '',
                ),
                RuleScopeKindEnum.group => context.l10n.group_x(
                  proposal.scopeId ?? '',
                ),
              },
              tone: StatusToneEnum.neutral,
              icon: Icons.account_tree_outlined,
            ),
            if (proposal.createdAt case final createdAt?)
              StatusChipWidget(
                label: context.l10n.created_x(
                  DateFormat.yMMMd(locale).format(createdAt),
                ),
                tone: StatusToneEnum.neutral,
              ),
            if (proposal.ruleId case final ruleId?)
              ActionChip(
                avatar: const Icon(Icons.rule, size: 18),
                label: Text(ruleId),
                onPressed: () => onOpenRule(ruleId),
              ),
            if (proposal.version case final version?)
              ActionChip(
                avatar: const Icon(Icons.commit, size: 18),
                label: Text(
                  version.length > 7 ? version.substring(0, 7) : version,
                ),
                onPressed: () => onOpenVersion(version),
              ),
          ],
        ),
        if (proposal.status == ProposalStatusEnum.open)
          FilledButton.icon(
            onPressed: onAskClaudeToApply,
            icon: const Icon(Icons.auto_awesome),
            label: Text(context.l10n.ask_claude_to_apply_to_its_layer),
          ),
      ],
    );
  }
}
