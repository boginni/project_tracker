import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import 'sync_verdicts_card.dart';

class SyncSummaryComponent extends StatelessWidget {
  const SyncSummaryComponent({
    super.key,
    required this.detail,
    required this.refactorSelection,
    required this.onToggleAllRefactors,
    required this.onStartRefactors,
    required this.onOpenVersion,
  });

  final SyncDetailEntity detail;
  final Set<String> refactorSelection;
  final VoidCallback onToggleAllRefactors;
  final VoidCallback onStartRefactors;
  final ValueSetter<String> onOpenVersion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sync = detail.sync;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(sync.id, style: theme.textTheme.headlineSmall),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusChipWidget(
              label: switch (sync.mode) {
                SyncModeEnum.audit => context.l10n.report_only,
                SyncModeEnum.refactor => context.l10n.check_and_fix,
              },
              tone: StatusToneEnum.neutral,
              icon: Icons.fact_check_outlined,
            ),
            if (sync.createdAt case final createdAt?)
              StatusChipWidget(
                label: DateFormat.yMMMd(locale).add_Hm().format(createdAt),
                tone: StatusToneEnum.neutral,
              ),
            if (sync.version case final version?)
              ActionChip(
                avatar: const Icon(Icons.commit, size: 18),
                label: Text(
                  version.length > 7 ? version.substring(0, 7) : version,
                ),
                onPressed: () => onOpenVersion(version),
              ),
          ],
        ),
        SyncVerdictsCard(
          detail: detail,
          refactorSelection: refactorSelection,
          onToggleAllRefactors: onToggleAllRefactors,
          onStartRefactors: onStartRefactors,
        ),
      ],
    );
  }
}
