import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/proposal_project_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import '../../../domain/dto/enums/fix_status_enum.dart';

class ProposalFixesComponent extends StatelessWidget {
  const ProposalFixesComponent({
    super.key,
    required this.projects,
    required this.selection,
    required this.onToggle,
    required this.onModeChanged,
    required this.onStartAgents,
  });

  final List<ProposalProjectEntity> projects;
  final Map<String, FixModeEnum> selection;
  final ValueSetter<String> onToggle;
  final void Function(String name, FixModeEnum mode) onModeChanged;
  final VoidCallback onStartAgents;

  @override
  Widget build(BuildContext context) {
    final sorted = [...projects]
      ..sort((a, b) {
        if (a.isInScope != b.isInScope) {
          return a.isInScope ? -1 : 1;
        }

        return a.project.name.compareTo(b.project.name);
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.apply_the_fix_to_projects,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                FilledButton.icon(
                  onPressed: selection.isEmpty ? null : onStartAgents,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(context.l10n.start_x_agents(selection.length)),
                ),
              ],
            ),
            for (final entry in sorted)
              _ProposalFixRow(
                entry: entry,
                mode: selection[entry.project.name],
                onToggle: () => onToggle(entry.project.name),
                onModeChanged: (mode) =>
                    onModeChanged(entry.project.name, mode),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProposalFixRow extends StatelessWidget {
  const _ProposalFixRow({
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
              for (final value in FixModeEnum.values)
                ButtonSegment(
                  value: value,
                  label: Text(_modeLabel(context, value)),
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
