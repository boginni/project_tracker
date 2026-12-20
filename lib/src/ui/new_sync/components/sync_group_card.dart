import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_candidate_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';

class SyncGroupCard extends StatelessWidget {
  const SyncGroupCard({
    super.key,
    required this.groupId,
    required this.members,
    required this.mode,
    required this.selection,
    required this.isOneAgent,
    required this.onToggleGroup,
    required this.onToggleProject,
    required this.onToggleOneAgent,
  });

  final String? groupId;
  final List<SyncCandidateEntity> members;
  final SyncModeEnum mode;
  final Set<String> selection;
  final bool isOneAgent;
  final VoidCallback onToggleGroup;
  final ValueSetter<String> onToggleProject;
  final VoidCallback onToggleOneAgent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = members
        .where((member) => selection.contains(member.project.name))
        .toList();
    final groupId = this.groupId;
    final oneAgentMinutes = selected.fold(
      0,
      (total, member) =>
          total + SyncCandidateEntity.estimateMinutes(member.sourceLines, mode),
    );
    final bool? isGroupSelected;

    if (selected.isEmpty) {
      isGroupSelected = false;
    } else if (selected.length == members.length) {
      isGroupSelected = true;
    } else {
      isGroupSelected = null;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              tristate: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: isGroupSelected,
              onChanged: (_) => onToggleGroup(),
              title: Text(
                groupId == null
                    ? context.l10n.without_a_group
                    : context.l10n.group_x(groupId),
                style: theme.textTheme.titleMedium,
              ),
              secondary: groupId == null
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Text(
                          isOneAgent && selected.isNotEmpty
                              ? context.l10n.one_agent_about_x_min(
                                  oneAgentMinutes,
                                )
                              : context.l10n.one_agent_for_the_group,
                          style: theme.textTheme.labelMedium,
                        ),
                        Switch(
                          value: isOneAgent,
                          onChanged: (_) => onToggleOneAgent(),
                        ),
                      ],
                    ),
            ),

            for (final member in members)
              CheckboxListTile(
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                value: selection.contains(member.project.name),
                onChanged: (_) => onToggleProject(member.project.name),
                title: Text(member.project.name),
                subtitle: Text(member.project.path),
                secondary: Text(
                  context.l10n.x_lines_about_y_min(
                    _shortCount(member.sourceLines),
                    SyncCandidateEntity.estimateMinutes(
                      member.sourceLines,
                      mode,
                    ),
                  ),
                  style: theme.textTheme.labelMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _shortCount(int lines) => lines >= 1000
      ? '${(lines / 1000).toStringAsFixed(lines >= 10000 ? 0 : 1)}k'
      : '$lines';
}
