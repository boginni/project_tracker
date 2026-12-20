import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_story_entity.dart';
import '../../../domain/dto/enums/story_stage_enum.dart';

class StoryActionsComponent extends StatelessWidget {
  const StoryActionsComponent({
    super.key,
    required this.story,
    required this.messageController,
    required this.isWorking,
    required this.onSendToProductOwner,
    required this.onApproveStory,
    required this.onRequestStoryChanges,
    required this.onApprovePlan,
    required this.onRequestPlanChanges,
    required this.onResumeAgent,
    required this.onCompleteStory,
  });

  final WorkspaceStoryEntity story;
  final TextEditingController messageController;
  final bool isWorking;
  final VoidCallback onSendToProductOwner;
  final VoidCallback onApproveStory;
  final VoidCallback onRequestStoryChanges;
  final VoidCallback onApprovePlan;
  final VoidCallback onRequestPlanChanges;
  final VoidCallback onResumeAgent;
  final VoidCallback onCompleteStory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final finished = story.tasks.where((task) => task.status.isFinished).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (story.stage) {
          StoryStageEnum.backlog => _Step(
            text: l10n.send_story_to_po_message,
            actions: [
              FilledButton.icon(
                onPressed: isWorking ? null : onSendToProductOwner,
                icon: const Icon(Icons.send),
                label: Text(l10n.send_to_the_po),
              ),
            ],
          ),
          StoryStageEnum.refining => _Step(
            text: story.isAgentStopped
                ? l10n.po_stopped_before_finishing
                : l10n.po_is_writing_the_story,
            actions: [
              if (story.isAgentStopped)
                FilledButton.icon(
                  onPressed: isWorking ? null : onResumeAgent,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.restore_the_agent),
                ),
            ],
          ),
          StoryStageEnum.storyReview => _Review(
            text: l10n.review_the_story_message,
            messageController: messageController,
            isWorking: isWorking,
            onApprove: onApproveStory,
            approveLabel: l10n.approve_story,
            onRequestChanges: onRequestStoryChanges,
          ),
          StoryStageEnum.planning => _Step(
            text: story.isAgentStopped
                ? l10n.tech_lead_stopped_before_finishing
                : l10n.tech_lead_is_planning_the_tasks,
            actions: [
              if (story.isAgentStopped)
                FilledButton.icon(
                  onPressed: isWorking ? null : onResumeAgent,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.restore_the_agent),
                ),
            ],
          ),
          StoryStageEnum.planReview => _Review(
            text: l10n.review_the_plan_message,
            messageController: messageController,
            isWorking: isWorking,
            onApprove: onApprovePlan,
            approveLabel: l10n.approve_plan,
            onRequestChanges: onRequestPlanChanges,
          ),
          StoryStageEnum.building when story.isBuilt => _Step(
            text: l10n.every_task_is_ready_to_test_message,
            actions: [
              FilledButton.icon(
                onPressed: isWorking ? null : onCompleteStory,
                icon: const Icon(Icons.done_all),
                label: Text(l10n.mark_story_done),
              ),
            ],
          ),
          StoryStageEnum.building => _Step(
            text: l10n.developers_are_working_x_of_y_finished(
              finished,
              story.tasks.length,
            ),
            actions: const [],
          ),
          StoryStageEnum.done => _Step(
            text: l10n.story_is_done,
            actions: const [],
          ),
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.text, required this.actions});

  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 16,
      children: [
        Expanded(child: Text(text)),
        ...actions,
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.text,
    required this.messageController,
    required this.isWorking,
    required this.onApprove,
    required this.approveLabel,
    required this.onRequestChanges,
  });

  final String text;
  final TextEditingController messageController;
  final bool isWorking;
  final VoidCallback onApprove;
  final String approveLabel;
  final VoidCallback onRequestChanges;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(text),
        TextField(
          controller: messageController,
          enabled: !isWorking,
          minLines: 2,
          maxLines: 8,
          decoration: InputDecoration(
            labelText: context.l10n.what_should_change,
            alignLabelWithHint: true,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            ListenableBuilder(
              listenable: messageController,
              builder: (context, child) {
                return OutlinedButton.icon(
                  onPressed: isWorking || messageController.text.trim().isEmpty
                      ? null
                      : onRequestChanges,
                  icon: const Icon(Icons.edit_note),
                  label: Text(context.l10n.request_changes),
                );
              },
            ),
            FilledButton.icon(
              onPressed: isWorking ? null : onApprove,
              icon: const Icon(Icons.check),
              label: Text(approveLabel),
            ),
          ],
        ),
      ],
    );
  }
}
