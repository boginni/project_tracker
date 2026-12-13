import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/principle_alignment_summary_entity.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';
import 'principle_alignment_widget.dart';

class PrinciplesAlignmentCard extends StatelessWidget {
  const PrinciplesAlignmentCard({
    super.key,
    required this.alignment,
    required this.onOpen,
  });

  final PrincipleAlignmentSummaryEntity alignment;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = switch (alignment.createdAt) {
      final createdAt? => DateFormat.yMMMd(locale).format(createdAt),
      null => alignment.runId,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onOpen,
        leading: const Icon(Icons.fact_check_outlined),
        title: Text(context.l10n.latest_alignment_check_x(date)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final verdict in AlignmentVerdictEnum.values)
                if (alignment.countOf(verdict) case final count when count > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Text('$count'),
                      PrincipleAlignmentWidget(verdict: verdict),
                    ],
                  ),
            ],
          ),
        ),
        trailing: TextButton(
          onPressed: onOpen,
          child: Text(context.l10n.open),
        ),
      ),
    );
  }
}
