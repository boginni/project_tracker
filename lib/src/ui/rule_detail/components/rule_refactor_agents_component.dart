import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/rule_refactor_target_entity.dart';

class RuleRefactorAgentsComponent extends StatelessWidget {
  const RuleRefactorAgentsComponent({
    super.key,
    required this.targets,
    required this.selection,
    required this.onToggle,
    required this.onToggleAll,
    required this.onStartAgents,
  });

  final List<RuleRefactorTargetEntity> targets;
  final Set<String> selection;
  final ValueSetter<String> onToggle;
  final VoidCallback onToggleAll;
  final VoidCallback onStartAgents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allSelected = targets.every(
      (target) => selection.contains(target.name),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    context.l10n.implement_the_rule_in_the_code,
                    style: textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: onToggleAll,
                  child: Text(
                    allSelected
                        ? context.l10n.select_none
                        : context.l10n.select_all,
                  ),
                ),
                FilledButton.icon(
                  onPressed: selection.isEmpty ? null : onStartAgents,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(context.l10n.start_x_agents(selection.length)),
                ),
              ],
            ),
            Text(
              context.l10n.one_claude_agent_per_project_refactor_message,
              style: textTheme.bodySmall,
            ),
            for (final target in targets)
              CheckboxListTile(
                value: selection.contains(target.name),
                onChanged: (_) => onToggle(target.name),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(target.name.replaceFirst('@', '')),
                subtitle: Text(
                  '${context.l10n.x_files_affected(target.refactor.affectedFiles)}'
                  ' · ${target.refactor.suggestion}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
