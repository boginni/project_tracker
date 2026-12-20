import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';
import 'principle_alignment_widget.dart';
import 'principle_importance_widget.dart';

class PrincipleTile extends StatelessWidget {
  const PrincipleTile({
    super.key,
    required this.principle,
    required this.onTap,
    this.alignment,
  });

  final HarnessPrincipleEntity principle;
  final VoidCallback onTap;
  final AlignmentVerdictEnum? alignment;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final isActive = principle.status == PrincipleStatusEnum.active;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          isActive ? Icons.lightbulb : Icons.lightbulb_outline,
        ),
        title: Text(principle.title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                principle.explanation.isNotEmpty
                    ? principle.explanation
                    : principle.statement,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (alignment case final alignment?)
                    PrincipleAlignmentWidget(verdict: alignment),
                  if (isActive == false)
                    StatusChipWidget(
                      label: context.l10n.under_analysis,
                      tone: StatusToneEnum.warning,
                      icon: Icons.science_outlined,
                    ),
                  if (principle.createdAt case final createdAt?)
                    StatusChipWidget(
                      label: context.l10n.created_x(
                        DateFormat.yMMMd(locale).format(createdAt),
                      ),
                      tone: StatusToneEnum.neutral,
                    ),
                ],
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            PrincipleImportanceWidget(
              importance: principle.importance,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
