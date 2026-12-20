import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_story_entity.dart';
import 'board_stage_widget.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    required this.onTap,
  });

  final WorkspaceStoryEntity story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final finished = story.tasks.where((task) => task.status.isFinished);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(story.title, style: Theme.of(context).textTheme.titleSmall),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  BoardStageWidget(stage: story.stage),
                  if (story.needsUser)
                    StatusChipWidget(
                      label: context.l10n.needs_you,
                      tone: StatusToneEnum.warning,
                    ),
                  if (story.isAgentStopped)
                    StatusChipWidget(
                      label: context.l10n.agent_stopped,
                      tone: StatusToneEnum.negative,
                    ),
                  if (story.tasks.isNotEmpty)
                    StatusChipWidget(
                      label: context.l10n.x_of_y_tasks(
                        finished.length,
                        story.tasks.length,
                      ),
                      tone: StatusToneEnum.neutral,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
