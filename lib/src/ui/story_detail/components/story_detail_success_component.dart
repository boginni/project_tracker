import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/story_detail_entity.dart';
import '../controllers/story_detail_store.dart';
import 'agent_brief_card.dart';
import 'story_actions_component.dart';
import 'story_document_component.dart';
import 'story_header_component.dart';
import 'story_task_tile.dart';

class StoryDetailSuccessComponent extends StatelessWidget {
  const StoryDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.store,
    required this.onSendToProductOwner,
    required this.onApproveStory,
    required this.onRequestStoryChanges,
    required this.onApprovePlan,
    required this.onRequestPlanChanges,
    required this.onResumeAgent,
    required this.onCompleteStory,
    required this.onToggleBrief,
    required this.onStartAnswering,
    required this.onCancelAnswering,
    required this.onAnswer,
    required this.onOpenFile,
  });

  final StoryDetailEntity detail;
  final StoryDetailStore store;
  final VoidCallback onSendToProductOwner;
  final VoidCallback onApproveStory;
  final VoidCallback onRequestStoryChanges;
  final VoidCallback onApprovePlan;
  final VoidCallback onRequestPlanChanges;
  final VoidCallback onResumeAgent;
  final VoidCallback onCompleteStory;
  final VoidCallback onToggleBrief;
  final ValueSetter<String> onStartAnswering;
  final VoidCallback onCancelAnswering;
  final VoidCallback onAnswer;
  final ValueSetter<String> onOpenFile;

  @override
  Widget build(BuildContext context) {
    final story = detail.story;
    final nextAgent = detail.nextAgent;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          sliver: SliverList.list(
            children: [
              StoryHeaderComponent(story: story),
              const SizedBox(height: 16),
              StoryActionsComponent(
                story: story,
                messageController: store.messageController,
                isWorking: store.isWorking,
                onSendToProductOwner: onSendToProductOwner,
                onApproveStory: onApproveStory,
                onRequestStoryChanges: onRequestStoryChanges,
                onApprovePlan: onApprovePlan,
                onRequestPlanChanges: onRequestPlanChanges,
                onResumeAgent: onResumeAgent,
                onCompleteStory: onCompleteStory,
              ),
              if (nextAgent != null) ...[
                const SizedBox(height: 12),
                AgentBriefCard(
                  agent: nextAgent,
                  isExpanded: store.isBriefExpanded,
                  onToggle: onToggleBrief,
                  onOpenFile: onOpenFile,
                ),
              ],
            ],
          ),
        ),
        if (story.storyMarkdown.isNotEmpty)
          StoryDocumentComponent(
            title: context.l10n.user_story,
            markdown: story.storyMarkdown,
            onOpen: () => onOpenFile(story.storyPath),
          ),
        if (story.planMarkdown.isNotEmpty)
          StoryDocumentComponent(
            title: context.l10n.plan,
            markdown: story.planMarkdown,
            onOpen: () => onOpenFile(story.planPath),
          ),
        if (story.tasks.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                context.l10n.tasks,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            sliver: SliverList.builder(
              itemCount: story.tasks.length,
              itemBuilder: (context, index) {
                final task = story.tasks[index];

                return StoryTaskTile(
                  task: task,
                  waitingOn: task.waitingOn(story.tasks),
                  isAnswering: store.answeringTaskId == task.id,
                  answerController: store.answerController,
                  isWorking: store.isWorking,
                  onStartAnswering: () => onStartAnswering(task.id),
                  onCancelAnswering: onCancelAnswering,
                  onAnswer: onAnswer,
                  onOpen: () => onOpenFile(task.filePath),
                );
              },
            ),
          ),
        ] else
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
