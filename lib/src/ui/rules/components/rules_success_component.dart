import 'package:flutter/material.dart';

import '../../../domain/dto/entities/rule_overview_entity.dart';
import 'rule_overview_tile.dart';

class RulesSuccessComponent extends StatelessWidget {
  const RulesSuccessComponent({
    super.key,
    required this.rules,
    required this.onTap,
  });

  final List<RuleOverviewEntity> rules;
  final ValueSetter<RuleOverviewEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: rules.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final overview = rules[index];

        return RuleOverviewTile(
          overview: overview,
          onTap: () => onTap(overview),
        );
      },
    );
  }
}
