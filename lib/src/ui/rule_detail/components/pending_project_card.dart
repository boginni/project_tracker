import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tracked_project_entity.dart';
import 'rule_report_status_chip.dart';

class PendingProjectCard extends StatelessWidget {
  const PendingProjectCard({
    super.key,
    required this.project,
  });

  final TrackedProjectEntity project;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    project.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(context.l10n.not_visited_yet_ask_claude_to_sync),
                ],
              ),
            ),
            const RuleReportStatusChip(status: null),
          ],
        ),
      ),
    );
  }
}
