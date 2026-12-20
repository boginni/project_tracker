import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_story_entity.dart';
import '../../../domain/dto/enums/workspace_column_enum.dart';
import 'story_card.dart';

class BoardColumnWidget extends StatelessWidget {
  const BoardColumnWidget({
    super.key,
    required this.column,
    required this.stories,
    required this.onOpenStory,
  });

  final WorkspaceColumnEnum column;
  final List<WorkspaceStoryEntity> stories;
  final ValueSetter<String> onOpenStory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 280,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                '${switch (column) {
                  WorkspaceColumnEnum.backlog => context.l10n.backlog,
                  WorkspaceColumnEnum.story => context.l10n.story,
                  WorkspaceColumnEnum.plan => context.l10n.plan,
                  WorkspaceColumnEnum.building => context.l10n.building,
                  WorkspaceColumnEnum.toTest => context.l10n.to_test,
                  WorkspaceColumnEnum.done => context.l10n.done,
                }} (${stories.length})',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];

                  return StoryCard(
                    story: story,
                    onTap: () => onOpenStory(story.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
