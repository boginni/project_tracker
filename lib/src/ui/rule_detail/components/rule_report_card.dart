import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/rule_report_entity.dart';
import 'rule_report_status_chip.dart';

class RuleReportCard extends StatelessWidget {
  const RuleReportCard({
    super.key,
    required this.report,
  });

  final RuleReportEntity report;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final refactor = report.refactor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    report.projectName.replaceFirst('@', ''),
                    style: textTheme.titleMedium,
                  ),
                ),
                if (report.updatedAt case final updatedAt?)
                  Text(
                    context.l10n.updated_x(
                      DateFormat.yMMMd(locale).add_Hm().format(updatedAt),
                    ),
                    style: textTheme.labelSmall,
                  ),
                RuleReportStatusChip(status: report.status),
              ],
            ),
            if (report.summary.isNotEmpty) SelectableText(report.summary),
            if (report.changes.isNotEmpty) ...[
              Text(context.l10n.changes, style: textTheme.titleSmall),
              for (final change in report.changes)
                SelectableText.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: change.file,
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      TextSpan(text: '  ${change.description}'),
                    ],
                  ),
                ),
            ],
            if (refactor != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        '${context.l10n.needs_refactor} · '
                        '${context.l10n.x_files_affected(refactor.affectedFiles)}',
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.onTertiaryContainer,
                        ),
                      ),
                      if (refactor.summary.isNotEmpty)
                        SelectableText(refactor.summary),
                      for (final example in refactor.examples)
                        SelectableText(
                          example,
                          style: const TextStyle(fontFamily: 'monospace'),
                        ),
                      if (refactor.suggestion.isNotEmpty)
                        SelectableText(refactor.suggestion),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
