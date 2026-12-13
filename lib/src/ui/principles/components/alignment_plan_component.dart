import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../../domain/dto/entities/alignment_plan_entity.dart';

class AlignmentPlanComponent extends StatelessWidget {
  const AlignmentPlanComponent({
    super.key,
    required this.plan,
    required this.isLoading,
    required this.isProcedureExpanded,
    required this.onSetupChanged,
    required this.onToggleProcedure,
  });

  final AlignmentPlanEntity plan;
  final bool isLoading;
  final bool isProcedureExpanded;
  final ValueSetter<String> onSetupChanged;
  final VoidCallback onToggleProcedure;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          DropdownButtonFormField<String>(
            initialValue: plan.detail.run.setupId,
            decoration: InputDecoration(
              labelText: context.l10n.setup,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final setup in plan.setups)
                DropdownMenuItem(
                  value: setup.id,
                  child: Text(setup.name),
                ),
            ],
            onChanged: isLoading
                ? null
                : (id) {
                    if (id != null) {
                      onSetupChanged(id);
                    }
                  },
          ),
          Text(
            context.l10n.x_active_principles_are_checked(
              plan.detail.entries.length,
            ),
          ),
          LabeledLinesWidget(
            label: context.l10n.starts_in,
            lines: [
              plan.detail.agent.workingDirectory,
            ],
          ),
          if (plan.detail.agent.filesLoadedAtStart.isNotEmpty)
            LabeledLinesWidget(
              label: context.l10n.loaded_at_start,
              lines: plan.detail.agent.filesLoadedAtStart,
            ),
          LabeledLinesWidget(
            label: context.l10n.told_to_read,
            lines: plan.detail.agent.filesToldToRead,
          ),
          Text(
            context.l10n.instructions,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          CodeBlockWidget(text: plan.detail.agent.prompt),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  title: Text(
                    context.l10n.procedure_the_agent_follows,
                  ),
                  subtitle: Text(plan.detail.procedurePath),
                  trailing: Icon(
                    isProcedureExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onTap: onToggleProcedure,
                ),
                if (isProcedureExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: MarkdownBody(
                      data: plan.detail.procedure.isEmpty
                          ? '—'
                          : plan.detail.procedure,
                      selectable: true,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
