import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_rule_entity.dart';
import '../../../domain/dto/enums/rule_scope_kind_enum.dart';

class RuleHeaderComponent extends StatelessWidget {
  const RuleHeaderComponent({
    super.key,
    required this.rule,
  });

  final HarnessRuleEntity rule;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(rule.title, style: textTheme.headlineSmall),
        Row(
          spacing: 8,
          children: [
            Text(rule.id, style: textTheme.labelMedium),
            StatusChipWidget(
              label: switch (rule.scopeKind) {
                RuleScopeKindEnum.all => context.l10n.all_projects,
                RuleScopeKindEnum.setup => context.l10n.setup_x(
                  rule.scopeId ?? '',
                ),
                RuleScopeKindEnum.group => context.l10n.group_x(
                  rule.scopeId ?? '',
                ),
              },
              tone: StatusToneEnum.neutral,
              icon: Icons.account_tree_outlined,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(context.l10n.you_said, style: textTheme.titleSmall),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: colorScheme.primary, width: 3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: SelectableText(
              rule.statement,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(context.l10n.interpretation, style: textTheme.titleSmall),
        SelectableText(rule.interpretation),
      ],
    );
  }
}
