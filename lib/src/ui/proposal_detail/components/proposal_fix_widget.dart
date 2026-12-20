import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/proposal_project_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import '../../../domain/dto/enums/fix_status_enum.dart';

class ProposalFixWidget extends StatelessWidget {
  const ProposalFixWidget({
    super.key,
    required this.entry,
    required this.mode,
    required this.onToggle,
    required this.onModeChanged,
  });

  final ProposalProjectEntity entry;
  final FixModeEnum? mode;
  final VoidCallback onToggle;
  final ValueSetter<FixModeEnum> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final mode = this.mode;
    final fix = entry.fix;

    return Row(
      spacing: 8,
      children: [
        Checkbox(value: mode != null, onChanged: (_) => onToggle()),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(entry.project.name),
              if (entry.isInScope)
                StatusChipWidget(
                  label: context.l10n.in_scope,
                  tone: StatusToneEnum.neutral,
                ),
              if (fix != null)
                Tooltip(
                  message: fix.summary,
                  child: StatusChipWidget(
                    label: switch (fix.status) {
                      FixStatusEnum.requested => context.l10n.fix_x_running(
                        _modeLabel(context, fix.mode),
                      ),
                      FixStatusEnum.done => context.l10n.fix_x_done(
                        _modeLabel(context, fix.mode),
                      ),
                      FixStatusEnum.failed => context.l10n.fix_x_failed(
                        _modeLabel(context, fix.mode),
                      ),
                    },
                    tone: switch (fix.status) {
                      FixStatusEnum.requested => StatusToneEnum.neutral,
                      FixStatusEnum.done => StatusToneEnum.positive,
                      FixStatusEnum.failed => StatusToneEnum.negative,
                    },
                  ),
                ),
            ],
          ),
        ),
        if (mode != null)
          SegmentedButton<FixModeEnum>(
            showSelectedIcon: false,
            segments: [
              for (final fixMode in FixModeEnum.values)
                ButtonSegment(
                  value: fixMode,
                  label: Text(_modeLabel(context, fixMode)),
                ),
            ],
            selected: {mode},
            onSelectionChanged: (selected) => onModeChanged(selected.single),
          ),
      ],
    );
  }

  String _modeLabel(BuildContext context, FixModeEnum mode) {
    return switch (mode) {
      FixModeEnum.harness => context.l10n.harness_and_docs,
      FixModeEnum.refactor => context.l10n.full_refactor,
    };
  }
}
