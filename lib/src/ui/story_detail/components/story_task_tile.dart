import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_task_entity.dart';
import '../../../domain/dto/enums/workspace_task_status_enum.dart';

class StoryTaskTile extends StatelessWidget {
  const StoryTaskTile({
    super.key,
    required this.task,
    required this.waitingOn,
    required this.isAnswering,
    required this.answerController,
    required this.isWorking,
    required this.onStartAnswering,
    required this.onCancelAnswering,
    required this.onAnswer,
    required this.onOpen,
  });

  final WorkspaceTaskEntity task;
  final List<String> waitingOn;
  final bool isAnswering;
  final TextEditingController answerController;
  final bool isWorking;
  final VoidCallback onStartAnswering;
  final VoidCallback onCancelAnswering;
  final VoidCallback onAnswer;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final needsAnswer =
        task.status == WorkspaceTaskStatusEnum.blocked ||
        task.status == WorkspaceTaskStatusEnum.failed;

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
                StatusChipWidget(
                  label: task.project,
                  tone: StatusToneEnum.neutral,
                ),
                Expanded(
                  child: Text(task.title, style: theme.textTheme.titleSmall),
                ),
                StatusChipWidget(
                  label: switch (task.status) {
                    WorkspaceTaskStatusEnum.todo when waitingOn.isNotEmpty =>
                      l10n.waiting,
                    WorkspaceTaskStatusEnum.todo => l10n.to_do,
                    WorkspaceTaskStatusEnum.running => l10n.running,
                    WorkspaceTaskStatusEnum.blocked => l10n.needs_you,
                    WorkspaceTaskStatusEnum.toTest => l10n.to_test,
                    WorkspaceTaskStatusEnum.done => l10n.done,
                    WorkspaceTaskStatusEnum.failed => l10n.failed,
                  },
                  tone: switch (task.status) {
                    WorkspaceTaskStatusEnum.blocked => StatusToneEnum.warning,
                    WorkspaceTaskStatusEnum.failed => StatusToneEnum.negative,
                    WorkspaceTaskStatusEnum.toTest ||
                    WorkspaceTaskStatusEnum.done => StatusToneEnum.positive,
                    _ => StatusToneEnum.neutral,
                  },
                ),
                IconButton(
                  tooltip: l10n.open_file,
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new),
                ),
              ],
            ),
            if (task.status == WorkspaceTaskStatusEnum.todo &&
                waitingOn.isNotEmpty)
              Text(
                l10n.waiting_on_x(waitingOn.join(', ')),
                style: theme.textTheme.bodySmall,
              ),
            if (task.status == WorkspaceTaskStatusEnum.running &&
                task.sessionStatus.isStopped)
              Text(
                l10n.developer_stopped_without_reporting,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            if (task.needs.isNotEmpty)
              Text(l10n.needs_x(task.needs), style: theme.textTheme.bodyMedium),
            if (task.summary.isNotEmpty) SelectableText(task.summary),
            if (task.howToTest.isNotEmpty)
              SelectableText(l10n.how_to_test_x(task.howToTest)),
            if (isAnswering) ...[
              TextField(
                controller: answerController,
                autofocus: true,
                enabled: !isWorking,
                minLines: 2,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: l10n.your_answer,
                  alignLabelWithHint: true,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: isWorking ? null : onCancelAnswering,
                    child: Text(l10n.cancel),
                  ),
                  FilledButton(
                    onPressed: isWorking ? null : onAnswer,
                    child: Text(l10n.send_and_restore_the_developer),
                  ),
                ],
              ),
            ] else if (needsAnswer ||
                (task.status == WorkspaceTaskStatusEnum.running &&
                    task.sessionStatus.isStopped))
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onStartAnswering,
                  icon: const Icon(Icons.reply),
                  label: Text(l10n.answer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
