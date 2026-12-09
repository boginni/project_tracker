import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_candidate_entity.dart';
import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/entities/sync_target_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import 'sync_agents_component.dart';
import 'sync_group_card.dart';

class NewSyncSuccessComponent extends StatelessWidget {
  const NewSyncSuccessComponent({
    super.key,
    required this.candidates,
    required this.targets,
    required this.minutesByTarget,
    required this.mode,
    required this.selection,
    required this.groupsAsOne,
    required this.isStarting,
    required this.plan,
    required this.expandedAgents,
    required this.isProcedureExpanded,
    required this.onModeChanged,
    required this.onToggleGroup,
    required this.onToggleProject,
    required this.onToggleGroupAsOne,
    required this.onStart,
    required this.onToggleAgent,
    required this.onToggleProcedure,
    required this.onOpenFile,
  });

  final List<SyncCandidateEntity> candidates;
  final List<SyncTargetEntity> targets;
  final List<int> minutesByTarget;
  final SyncModeEnum mode;
  final Set<String> selection;
  final Set<String> groupsAsOne;
  final bool isStarting;
  final SyncDetailEntity? plan;
  final Set<String> expandedAgents;
  final bool isProcedureExpanded;
  final ValueSetter<SyncModeEnum> onModeChanged;
  final ValueSetter<String?> onToggleGroup;
  final ValueSetter<String> onToggleProject;
  final ValueSetter<String> onToggleGroupAsOne;
  final VoidCallback onStart;
  final ValueSetter<String> onToggleAgent;
  final VoidCallback onToggleProcedure;
  final ValueSetter<String> onOpenFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groupIds =
        {
            for (final candidate in candidates) candidate.groupId,
          }.toList()
          ..sort((a, b) => (a ?? '\u{10FFFF}').compareTo(b ?? '\u{10FFFF}'));
    final longest = minutesByTarget.fold(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(context.l10n.mode, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<SyncModeEnum>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: SyncModeEnum.audit,
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(context.l10n.report_only),
                  ),
                  ButtonSegment(
                    value: SyncModeEnum.refactor,
                    icon: const Icon(Icons.construction),
                    label: Text(context.l10n.check_and_fix),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: (selected) =>
                    onModeChanged(selected.single),
              ),
              const SizedBox(height: 8),
              Text(
                switch (mode) {
                  SyncModeEnum.audit =>
                    context.l10n.agents_check_the_code_and_write_a_report,
                  SyncModeEnum.refactor =>
                    context.l10n.agents_check_and_fix_in_one_pass,
                },
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Text(context.l10n.projects, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final groupId in groupIds)
                SyncGroupCard(
                  groupId: groupId,
                  members: candidates
                      .where((candidate) => candidate.groupId == groupId)
                      .toList(),
                  mode: mode,
                  selection: selection,
                  isOneAgent: groupsAsOne.contains(groupId),
                  onToggleGroup: () => onToggleGroup(groupId),
                  onToggleProject: onToggleProject,
                  onToggleOneAgent: () {
                    if (groupId != null) {
                      onToggleGroupAsOne(groupId);
                    }
                  },
                ),
              const SizedBox(height: 24),
              SyncAgentsComponent(
                plan: plan,
                expandedAgents: expandedAgents,
                isProcedureExpanded: isProcedureExpanded,
                onToggleAgent: onToggleAgent,
                onToggleProcedure: onToggleProcedure,
                onOpenFile: onOpenFile,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Text(
                  targets.isEmpty
                      ? context.l10n.pick_the_projects_to_check
                      : context.l10n.x_agents_roughly_y_min_in_parallel(
                          targets.length,
                          longest,
                        ),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: targets.isEmpty || isStarting ? null : onStart,
                icon: const Icon(Icons.play_arrow),
                label: Text(context.l10n.start_sync),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
